import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

abstract class ScanState {}
class ScanInitial extends ScanState {}
class ScanLoading extends ScanState {}
class ScanSuccess extends ScanState {
  final String label;
  final double confidence;
  ScanSuccess(this.label, this.confidence);
}
class ScanError extends ScanState { final String message; ScanError(this.message); }

class ScanCubit extends Cubit<ScanState> {
  Interpreter? _interpreter;
  List<String>? _labels;

  ScanCubit() : super(ScanInitial()) {
    initModel();
  }

  Future<void> initModel() async {
    try {
      // Load the MobileNetV2 model
      _interpreter = await Interpreter.fromAsset('assets/fixed_plant_model.tflite');
      
      // ✅ Load labels from assets using rootBundle (correct for Flutter assets)
      final labelData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelData.split('\n').where((l) => l.trim().isNotEmpty).toList();
      
    } catch (e) {
      emit(ScanError("Failed to load AI assets: $e"));
    }
  }

  Future<void> analyzeImage(File imageFile) async {
    if (_interpreter == null) {
      emit(ScanError("Model not initialized"));
      return;
    }

    emit(ScanLoading());

    try {
      // 1. ✅ IMAGE PRE-PROCESSING (Crucial for MobileNetV2)
      // Read image file and decode
      final imageData = imageFile.readAsBytesSync();
      img.Image? originalImage = img.decodeImage(imageData);
      if (originalImage == null) throw Exception("Could not decode image");

      // Resize to 224x224 as required by the CNN architecture
      img.Image resizedImage = img.copyResize(originalImage, width: 224, height: 224);

      // Convert image to a 4D Float32 list [1, 224, 224, 3]
      var input = List.generate(
        1,
        (index) => List.generate(
          224,
          (y) => List.generate(
            224,
            (x) {
              final pixel = resizedImage.getPixel(x, y);
              // Normalize RGB values to [0.0, 1.0] or [-1.0, 1.0] 
              // depending on your specific model training
              return [
                pixel.r / 255.0,
                pixel.g / 255.0,
                pixel.b / 255.0,
              ];
            },
          ),
        ),
      );

      // 2. ✅ PREPARE OUTPUT BUFFER
      // Example: If you have 10 classes in your model
      var output = List<double>.filled(_labels?.length ?? 1, 0).reshape([1, _labels?.length ?? 1]);

      // 3. ✅ RUN INFERENCE
      _interpreter!.run(input, output);

      // 4. ✅ POST-PROCESSING
      List<double> results = List<double>.from(output[0]);
      double maxScore = -1;
      int maxIdx = -1;

      for (int i = 0; i < results.length; i++) {
        if (results[i] > maxScore) {
          maxScore = results[i];
          maxIdx = i;
        }
      }

      if (maxIdx != -1 && maxScore > 0.5) {
        final resultLabel = _labels != null ? _labels![maxIdx] : "Unknown Plant";
        emit(ScanSuccess(resultLabel, maxScore));
      } else {
        emit(ScanError("Low confidence detection. Please try again."));
      }

    } catch (e) {
      emit(ScanError("Inference Error: ${e.toString()}"));
    }
  }
}