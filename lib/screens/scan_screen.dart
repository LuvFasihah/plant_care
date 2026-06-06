import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:plantcare/logic/scan_cubit.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';

// ── Disease info model ─────────────────────────────────────────

class DiseaseInfo {
  final String displayName;
  final String plant;
  final String pathogenType;
  final String severity;
  final bool isHealthy;
  final List<Map<String, dynamic>> recommendations;

  const DiseaseInfo({
    required this.displayName,
    required this.plant,
    required this.pathogenType,
    required this.severity,
    required this.isHealthy,
    required this.recommendations,
  });
}

// ── Recommendation constants ───────────────────────────────────

const _healthy = [
  {
    'type': 'Knowledge-Based',
    'weight': '50%',
    'treatment': 'No treatment needed. Continue regular watering and fertilising.',
    'icon': Icons.check_circle_outline,
    'color': 0xFF00796B,
  },
  {
    'type': 'Content-Based',
    'weight': '30%',
    'treatment': 'Monitor weekly for early symptoms. Remove any yellowing leaves promptly.',
    'icon': Icons.visibility_outlined,
    'color': 0xFF2E7D32,
  },
  {
    'type': 'Popularity-Based',
    'weight': '20%',
    'treatment': 'Apply organic compost monthly to maintain soil health and plant immunity.',
    'icon': Icons.spa_outlined,
    'color': 0xFF5D4037,
  },
];

const _fungicideRecs = [
  {
    'type': 'Knowledge-Based',
    'weight': '50%',
    'treatment': 'Apply copper-based fungicide every 7–10 days. Remove and destroy infected leaves.',
    'icon': Icons.science_outlined,
    'color': 0xFF2E7D32,
  },
  {
    'type': 'Content-Based',
    'weight': '30%',
    'treatment': 'Neem oil spray (organic) — mix 2ml per litre of water. Apply in the evening.',
    'icon': Icons.spa_outlined,
    'color': 0xFF00796B,
  },
  {
    'type': 'Popularity-Based',
    'weight': '20%',
    'treatment': 'Improve air circulation, avoid overhead watering, rotate crops next season.',
    'icon': Icons.air_outlined,
    'color': 0xFF5D4037,
  },
];

const _bacterialRecs = [
  {
    'type': 'Knowledge-Based',
    'weight': '50%',
    'treatment': 'Apply copper-based bactericide. Remove infected plant parts immediately.',
    'icon': Icons.science_outlined,
    'color': 0xFF2E7D32,
  },
  {
    'type': 'Content-Based',
    'weight': '30%',
    'treatment': 'Use Bacillus subtilis (organic bio-fungicide) as a preventive spray.',
    'icon': Icons.spa_outlined,
    'color': 0xFF00796B,
  },
  {
    'type': 'Popularity-Based',
    'weight': '20%',
    'treatment': 'Disinfect tools with 70% alcohol. Avoid working with wet plants.',
    'icon': Icons.cut_outlined,
    'color': 0xFF5D4037,
  },
];

const _viralRecs = [
  {
    'type': 'Knowledge-Based',
    'weight': '50%',
    'treatment': 'No cure for viral infections. Remove and destroy infected plants immediately.',
    'icon': Icons.delete_outline,
    'color': 0xFFD32F2F,
  },
  {
    'type': 'Content-Based',
    'weight': '30%',
    'treatment': 'Control whitefly/aphid vectors with insecticidal soap or neem oil spray.',
    'icon': Icons.spa_outlined,
    'color': 0xFF00796B,
  },
  {
    'type': 'Popularity-Based',
    'weight': '20%',
    'treatment': 'Use reflective mulch to deter insects. Plant virus-resistant varieties next season.',
    'icon': Icons.shield_outlined,
    'color': 0xFF5D4037,
  },
];

const _miteRecs = [
  {
    'type': 'Knowledge-Based',
    'weight': '50%',
    'treatment': 'Apply miticide (abamectin or bifenazate). Spray both sides of leaves thoroughly.',
    'icon': Icons.science_outlined,
    'color': 0xFF2E7D32,
  },
  {
    'type': 'Content-Based',
    'weight': '30%',
    'treatment': 'Neem oil or insecticidal soap spray — effective organic miticide. Repeat weekly.',
    'icon': Icons.spa_outlined,
    'color': 0xFF00796B,
  },
  {
    'type': 'Popularity-Based',
    'weight': '20%',
    'treatment': 'Increase humidity around plants. Introduce predatory mites (Phytoseiidae) as biocontrol.',
    'icon': Icons.water_drop_outlined,
    'color': 0xFF5D4037,
  },
];

// ── Knowledge base ─────────────────────────────────────────────

final Map<String, DiseaseInfo> _knowledgeBase = {
  'Apple___Apple_scab': DiseaseInfo(
    displayName: 'Apple Scab', plant: 'Apple',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Apple___Black_rot': DiseaseInfo(
    displayName: 'Black Rot', plant: 'Apple',
    pathogenType: 'Fungal', severity: 'Severe', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Apple___Cedar_apple_rust': DiseaseInfo(
    displayName: 'Cedar Apple Rust', plant: 'Apple',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Apple___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Apple',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Blueberry___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Blueberry',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Cherry_(including_sour)___Powdery_mildew': DiseaseInfo(
    displayName: 'Powdery Mildew', plant: 'Cherry',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Cherry_(including_sour)___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Cherry',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot': DiseaseInfo(
    displayName: 'Gray Leaf Spot', plant: 'Corn',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Corn_(maize)___Common_rust_': DiseaseInfo(
    displayName: 'Common Rust', plant: 'Corn',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Corn_(maize)___Northern_Leaf_Blight': DiseaseInfo(
    displayName: 'Northern Leaf Blight', plant: 'Corn',
    pathogenType: 'Fungal', severity: 'Severe', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Corn_(maize)___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Corn',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Grape___Black_rot': DiseaseInfo(
    displayName: 'Black Rot', plant: 'Grape',
    pathogenType: 'Fungal', severity: 'Severe', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Grape___Esca_(Black_Measles)': DiseaseInfo(
    displayName: 'Esca (Black Measles)', plant: 'Grape',
    pathogenType: 'Fungal', severity: 'Severe', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)': DiseaseInfo(
    displayName: 'Leaf Blight', plant: 'Grape',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Grape___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Grape',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Orange___Haunglongbing_(Citrus_greening)': DiseaseInfo(
    displayName: 'Citrus Greening (HLB)', plant: 'Orange',
    pathogenType: 'Bacterial', severity: 'Severe', isHealthy: false,
    recommendations: _bacterialRecs,
  ),
  'Peach___Bacterial_spot': DiseaseInfo(
    displayName: 'Bacterial Spot', plant: 'Peach',
    pathogenType: 'Bacterial', severity: 'Moderate', isHealthy: false,
    recommendations: _bacterialRecs,
  ),
  'Peach___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Peach',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Pepper,_bell___Bacterial_spot': DiseaseInfo(
    displayName: 'Bacterial Spot', plant: 'Bell Pepper',
    pathogenType: 'Bacterial', severity: 'Moderate', isHealthy: false,
    recommendations: _bacterialRecs,
  ),
  'Pepper,_bell___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Bell Pepper',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Potato___Early_blight': DiseaseInfo(
    displayName: 'Early Blight', plant: 'Potato',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Potato___Late_blight': DiseaseInfo(
    displayName: 'Late Blight', plant: 'Potato',
    pathogenType: 'Fungal', severity: 'Severe', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Potato___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Potato',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Raspberry___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Raspberry',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Soybean___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Soybean',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Squash___Powdery_mildew': DiseaseInfo(
    displayName: 'Powdery Mildew', plant: 'Squash',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Strawberry___Leaf_scorch': DiseaseInfo(
    displayName: 'Leaf Scorch', plant: 'Strawberry',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Strawberry___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Strawberry',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
  'Tomato___Bacterial_spot': DiseaseInfo(
    displayName: 'Bacterial Spot', plant: 'Tomato',
    pathogenType: 'Bacterial', severity: 'Moderate', isHealthy: false,
    recommendations: _bacterialRecs,
  ),
  'Tomato___Early_blight': DiseaseInfo(
    displayName: 'Early Blight', plant: 'Tomato',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Tomato___Late_blight': DiseaseInfo(
    displayName: 'Late Blight', plant: 'Tomato',
    pathogenType: 'Fungal', severity: 'Severe', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Tomato___Leaf_Mold': DiseaseInfo(
    displayName: 'Leaf Mold', plant: 'Tomato',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Tomato___Septoria_leaf_spot': DiseaseInfo(
    displayName: 'Septoria Leaf Spot', plant: 'Tomato',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Tomato___Spider_mites Two-spotted_spider_mite': DiseaseInfo(
    displayName: 'Spider Mites', plant: 'Tomato',
    pathogenType: 'Pest', severity: 'Moderate', isHealthy: false,
    recommendations: _miteRecs,
  ),
  'Tomato___Target_Spot': DiseaseInfo(
    displayName: 'Target Spot', plant: 'Tomato',
    pathogenType: 'Fungal', severity: 'Moderate', isHealthy: false,
    recommendations: _fungicideRecs,
  ),
  'Tomato___Tomato_Yellow_Leaf_Curl_Virus': DiseaseInfo(
    displayName: 'Yellow Leaf Curl Virus', plant: 'Tomato',
    pathogenType: 'Viral', severity: 'Severe', isHealthy: false,
    recommendations: _viralRecs,
  ),
  'Tomato___Tomato_mosaic_virus': DiseaseInfo(
    displayName: 'Mosaic Virus', plant: 'Tomato',
    pathogenType: 'Viral', severity: 'Moderate', isHealthy: false,
    recommendations: _viralRecs,
  ),
  'Tomato___healthy': DiseaseInfo(
    displayName: 'Healthy', plant: 'Tomato',
    pathogenType: 'None', severity: 'None', isHealthy: true,
    recommendations: _healthy,
  ),
};

// ── ScanScreen ─────────────────────────────────────────────────

class ScanScreen extends StatefulWidget {
  final String? preSelectedPlant;
  final List<String> preSelectedSymptoms;
  final bool openGallery;

  const ScanScreen({
    super.key,
    this.preSelectedPlant,
    this.preSelectedSymptoms = const [],
    this.openGallery = false,
  });

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  // Model
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _modelReady = false;

  // UI state
  bool _isAnalysing = false;
  File? _selectedImage;

  final ImagePicker _picker = ImagePicker();

  // ── Lifecycle ───────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadModel();
    if (widget.openGallery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pickImage(ImageSource.gallery);
      });
    }
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }

  // ── Model loading ───────────────────────────────────────────

  Future<void> _loadModel() async {
    try {
      final labelsData = await DefaultAssetBundle.of(context)
          .loadString('assets/labels.txt');
      _labels = labelsData
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      _interpreter =
          await Interpreter.fromAsset('assets/plant_model.tflite');

      if (mounted) setState(() => _modelReady = true);
      debugPrint('✅ Model loaded — ${_labels.length} classes');
    } catch (e) {
      debugPrint('❌ Model load error: $e');
    }
  }

  // ── Image picking ───────────────────────────────────────────

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 640,
      );
      if (picked == null) return;

      setState(() {
        _selectedImage = File(picked.path);
      });

      await _runInference(_selectedImage!);
    } catch (e) {
      debugPrint('❌ Image pick error: $e');
      _showError('Could not access camera/gallery. Check permissions.');
    }
  }

  // ── CNN Inference ── navigates to ResultScreen ──────────────

  Future<void> _runInference(File imageFile) async {
    if (_interpreter == null) {
      _showError('Model not ready yet. Please wait.');
      return;
    }

    setState(() => _isAnalysing = true);

    try {
      // 1. Load and decode image
      final bytes = await imageFile.readAsBytes();
      img.Image? decoded = img.decodeImage(bytes);
      if (decoded == null) throw Exception('Could not decode image');

      // 2. Resize to 224×224
      final resized = img.copyResize(decoded, width: 224, height: 224);

      // 3. Normalise pixels to [0, 1] float32
      final input = List.generate(
        1,
        (_) => List.generate(
          224,
          (y) => List.generate(
            224,
            (x) {
              final pixel = resized.getPixel(x, y);
              return [
                pixel.r / 255.0,
                pixel.g / 255.0,
                pixel.b / 255.0,
              ];
            },
          ),
        ),
      );

      // 4. Prepare output buffer [1, 38]
      final output = List.filled(1 * _labels.length, 0.0)
          .reshape([1, _labels.length]);

      // 5. Run model
      _interpreter!.run(input, output);

      // 6. Get all scores and sort for top 3
      final scores = List<double>.from(output[0] as List);
      final indexed = scores
          .asMap()
          .entries
          .map((e) => {'index': e.key, 'score': e.value})
          .toList();
      indexed.sort((a, b) =>
          (b['score'] as double).compareTo(a['score'] as double));

      // 7. Top prediction
      final topIndex = indexed[0]['index'] as int;
      final topScore = (indexed[0]['score'] as double) * 100;
      final topLabel = _labels[topIndex];

      // 8. Top 3 predictions
      final top3 = indexed.take(3).map((e) {
        return {
          'label': _labels[e['index'] as int],
          'confidence': (e['score'] as double) * 100,
        };
      }).toList();

      // 9. Get disease info from knowledge base
      final info = _knowledgeBase[topLabel];

      // 10. Build full detail for ResultScreen
      final detail = getDetail(
        topLabel,
        displayName: info?.displayName ??
            topLabel.split('___').last.replaceAll('_', ' '),
        plant: info?.plant ??
            topLabel.split('___').first.replaceAll('_', ' '),
        pathogenType: info?.pathogenType ?? 'Unknown',
        severity: info?.severity ?? 'Unknown',
        isHealthy: info?.isHealthy ?? false,
        recommendations:
            info?.recommendations.cast<Map<String, dynamic>>() ?? [],
      );

      if (mounted) {
        setState(() => _isAnalysing = false);

        // 11. Navigate to ResultScreen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              image: imageFile,
              label: topLabel,
              confidence: topScore,
              topPredictions: top3.cast<Map<String, dynamic>>(),
              detail: detail,
            ),
          ),
        );
      }

      debugPrint('✅ Result: $topLabel (${topScore.toStringAsFixed(1)}%)');
    } catch (e) {
      debugPrint('❌ Inference error: $e');
      if (mounted) {
        setState(() => _isAnalysing = false);
        _showError('Analysis failed. Please try another image.');
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Scan plant'),
      ),
      body: BlocConsumer<ScanCubit, ScanState>(
      listener: (context, state) {
        if (state is ScanSuccess) {
          // ✅ When AI is done, navigate to results automatically
          Navigator.pushNamed(
            context, 
            '/result', 
            arguments: {'label': state.label, 'confidence': state.confidence}
          );
        } else if (state is ScanError) {
          _showError(state.message);
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            _buildScanView(state),
            if (state is ScanLoading)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 16),
                      Text("Analyzing Leaf Health...", 
                           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

  // ── Scan view ───────────────────────────────────────────────

  Widget _buildScanView(ScanState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 12),

          // Viewfinder / image preview
          Container(
            width: double.infinity,
            height: 280,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(20),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Show selected image or placeholder
                  if (_selectedImage != null)
                    Image.file(
                      _selectedImage!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    )
                  else
                    ...[
                      ..._buildCorners(),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.eco_outlined,
                            color: Colors.white.withOpacity(0.3),
                            size: 52,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Point camera at a leaf',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],

                  // Analysing overlay
                  if (_isAnalysing)
                    Container(
                      color: Colors.black.withOpacity(0.6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(
                            color: AppColors.primaryLight,
                            strokeWidth: 2.5,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Analysing with MobileNetV2...',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Model status indicator
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: (_modelReady
                                ? AppColors.teal
                                : AppColors.amber)
                            .withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.circle,
                              color: Colors.white, size: 7),
                          const SizedBox(width: 5),
                          Text(
                            _modelReady
                                ? 'Model ready'
                                : 'Loading model...',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Model info pill
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryPale,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.memory_outlined,
                    color: AppColors.primary, size: 16),
                const SizedBox(width: 8),
                Text(
                  _modelReady
                      ? 'MobileNetV2 · ${_labels.length} classes · On-device'
                      : 'Loading MobileNetV2 model...',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: state is ScanLoading
                      ? null
                      : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined,
                      size: 18),
                  label: const Text('Upload image'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: state is ScanLoading
                      ? null
                      : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined,
                      size: 18),
                  label: const Text('Take photo'),
                  style: ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          _buildTips(),
        ],
      ),
    );
  }

  // ── Corner brackets ─────────────────────────────────────────

  List<Widget> _buildCorners() {
    const size = 28.0;
    const thick = 3.0;

    Widget corner(double rx, double ry) => Positioned(
          top: ry == 0 ? 16 : null,
          bottom: ry == 1 ? 16 : null,
          left: rx == 0 ? 16 : null,
          right: rx == 1 ? 16 : null,
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter:
                  _CornerPainter(rx: rx, ry: ry, thick: thick),
            ),
          ),
        );

    return [corner(0, 0), corner(1, 0), corner(0, 1), corner(1, 1)];
  }

  // ── Photo tips ──────────────────────────────────────────────

  Widget _buildTips() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.brownPale,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.brownLight.withOpacity(0.3), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tips_and_updates_outlined,
                  color: AppColors.brown, size: 16),
              SizedBox(width: 6),
              Text(
                'Photo tips for best accuracy',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...[
            'Fill the frame with the affected leaf',
            'Ensure good, even lighting — avoid harsh sunlight',
            'Keep the camera steady to avoid blur',
            'Capture both sides of the leaf if possible',
          ].map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.fiber_manual_record,
                      size: 7, color: AppColors.brownLight),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tip,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMid),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Corner painter ─────────────────────────────────────────────

class _CornerPainter extends CustomPainter {
  final double rx;
  final double ry;
  final double thick;

  const _CornerPainter(
      {required this.rx, required this.ry, required this.thick});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryLight
      ..strokeWidth = thick
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final x = rx == 0 ? 0.0 : size.width;
    final y = ry == 0 ? 0.0 : size.height;
    final dx = rx == 0 ? size.width * 0.55 : -size.width * 0.55;
    final dy = ry == 0 ? size.height * 0.55 : -size.height * 0.55;

    final path = Path()
      ..moveTo(x + dx, y)
      ..lineTo(x, y)
      ..lineTo(x, y + dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
