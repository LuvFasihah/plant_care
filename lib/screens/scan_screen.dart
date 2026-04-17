import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart'; 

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
  bool _hasResult = false;
  File? _selectedImage;

  // Result
  String? _detectedLabel;
  double? _confidence;
  DiseaseInfo? _diseaseInfo;

  final ImagePicker _picker = ImagePicker();
  final DatabaseService _db = DatabaseService(); 

  Future<void> _saveToJournal() async {
  if (_selectedImage == null || _diseaseInfo == null) return;

  try {
    final record = ScanRecord(
      plant: _diseaseInfo!.plant,
      disease: _detectedLabel ?? '',
      displayName: _diseaseInfo!.displayName,
      confidence: _confidence ?? 0.0,
      pathogenType: _diseaseInfo!.pathogenType,
      severity: _diseaseInfo!.severity,
      isHealthy: _diseaseInfo!.isHealthy,
      imagePath: _selectedImage!.path,
      scannedAt: DateTime.now(),
    );

    await _db.insertScan(record);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text('${_diseaseInfo!.plant} saved to Plant Journal!'),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  } catch (e) {
    debugPrint('❌ Save error: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save. Please try again.'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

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

      _interpreter = await Interpreter.fromAsset('assets/plant_model.tflite');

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
        _hasResult = false;
      });

      await _runInference(_selectedImage!);
    } catch (e) {
      debugPrint('❌ Image pick error: $e');
      _showError('Could not access camera/gallery. Check permissions.');
    }
  }

  // ── CNN Inference ───────────────────────────────────────────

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

      // 2. Resize to 224x224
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

      // 6. Get top result
      final scores = List<double>.from(output[0] as List);
      int topIndex = 0;
      double topScore = scores[0];
      for (int i = 1; i < scores.length; i++) {
        if (scores[i] > topScore) {
          topScore = scores[i];
          topIndex = i;
        }
      }

      final label = _labels[topIndex];
      final confidence = topScore * 100;
      final info = _knowledgeBase[label];

      if (mounted) {
        setState(() {
          _detectedLabel = label;
          _confidence = confidence;
          _diseaseInfo = info;
          _isAnalysing = false;
          _hasResult = true;
        });
      }

      debugPrint('✅ Result: $label (${confidence.toStringAsFixed(1)}%)');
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

  void _reset() {
    setState(() {
      _hasResult = false;
      _isAnalysing = false;
      _selectedImage = null;
      _detectedLabel = null;
      _confidence = null;
      _diseaseInfo = null;
    });
  }

  // ── Build ───────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Scan Plant'),
        actions: [
          if (_hasResult)
            TextButton(
              onPressed: _reset,
              child: const Text('New Scan',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
        ],
      ),
      body: _hasResult ? _buildResult() : _buildScanView(),
    );
  }

  // ── Scan view ───────────────────────────────────────────────

  Widget _buildScanView() {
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
                    Image.file(_selectedImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity)
                  else
                    ...[
                      ..._buildCorners(),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.eco_outlined,
                              color: Colors.white.withOpacity(0.3), size: 52),
                          const SizedBox(height: 12),
                          Text('Point camera at a leaf',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 13)),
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
                              color: AppColors.primaryLight, strokeWidth: 2.5),
                          const SizedBox(height: 16),
                          Text('Analysing with MobileNetV2...',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 13)),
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
                        color: (_modelReady ? AppColors.teal : AppColors.amber)
                            .withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle,
                              color: Colors.white,
                              size: 7),
                          const SizedBox(width: 5),
                          Text(
                            _modelReady ? 'Model ready' : 'Loading model...',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryPale,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.memory_rounded,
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
                  onPressed: _isAnalysing
                      ? null
                      : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Upload Image'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isAnalysing
                      ? null
                      : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Take Photo'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
              painter: _CornerPainter(rx: rx, ry: ry, thick: thick),
            ),
          ),
        );

    return [corner(0, 0), corner(1, 0), corner(0, 1), corner(1, 1)];
  }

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
              Text('Photo tips for best accuracy',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brown)),
            ],
          ),
          const SizedBox(height: 10),
          ...[
            'Fill the frame with the affected leaf',
            'Ensure good, even lighting — avoid harsh sunlight',
            'Keep the camera steady to avoid blur',
            'Capture both sides of the leaf if possible',
          ].map((tip) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.fiber_manual_record,
                        size: 7, color: AppColors.brownLight),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(tip,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textMid))),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // ── Result view ─────────────────────────────────────────────

  Widget _buildResult() {
    final info = _diseaseInfo;
    final confidence = _confidence ?? 0.0;
    final isHealthy = info?.isHealthy ?? false;
    final statusColor = isHealthy ? AppColors.teal : AppColors.red;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selected image thumbnail
          if (_selectedImage != null)
            Container(
              width: double.infinity,
              height: 180,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: FileImage(_selectedImage!),
                  fit: BoxFit.cover,
                ),
              ),
            ),

          // Detection result card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: statusColor.withOpacity(0.25), width: 0.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isHealthy
                            ? Icons.check_circle_outline_rounded
                            : Icons.pest_control_rounded,
                        color: statusColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHealthy ? 'Plant is Healthy' : 'Disease Detected',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMid),
                          ),
                          Text(
                            info?.displayName ?? _detectedLabel ?? 'Unknown',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Confidence bar
                Row(
                  children: [
                    const Text('Confidence',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textMid)),
                    const Spacer(),
                    Text(
                      '${confidence.toStringAsFixed(1)}%',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: confidence / 100,
                    minHeight: 7,
                    backgroundColor: AppColors.divider,
                    valueColor: AlwaysStoppedAnimation<Color>(
                        confidence >= 80
                            ? AppColors.primary
                            : AppColors.amber),
                  ),
                ),

                // Low confidence warning
                if (confidence < 60) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.amber.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: AppColors.amber, size: 16),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Low confidence — try a clearer, well-lit photo of the leaf.',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.amber),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    if (info?.pathogenType != null &&
                        info!.pathogenType != 'None')
                      _Chip(info.pathogenType, AppColors.amber),
                    if (info?.severity != null && info!.severity != 'None')
                      _Chip(info.severity, statusColor),
                    if (info?.plant != null)
                      _Chip(info!.plant, AppColors.primary),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Recommendations
          const Row(
            children: [
              Icon(Icons.recommend_outlined,
                  color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text('Personalised Recommendations',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark)),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Multi-model fusion: 50% knowledge · 30% content · 20% popularity',
            style: TextStyle(
                fontSize: 11,
                color: AppColors.textLight,
                fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 14),

          if (info != null)
            ...info.recommendations.asMap().entries.map((e) {
              final rec = e.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RecommendationCard(
                  rank: e.key + 1,
                  type: rec['type'] as String,
                  weight: rec['weight'] as String,
                  treatment: rec['treatment'] as String,
                  icon: rec['icon'] as IconData,
                  color: Color(rec['color'] as int),
                ),
              );
            }),

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveToJournal,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Save to Plant Journal'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Helper widgets ─────────────────────────────────────────────

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final int rank;
  final String type;
  final String weight;
  final String treatment;
  final IconData icon;
  final Color color;

  const _RecommendationCard({
    required this.rank,
    required this.type,
    required this.weight,
    required this.treatment,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(type,
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMid)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(weight,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: color)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(treatment,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textDark,
                        height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
