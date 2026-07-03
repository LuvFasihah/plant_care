import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'scan_screen.dart';

// ── Symptom-to-disease knowledge map ───────────────────────────
// Each disease entry: plant, displayName, severity, pathogenType,
// matchingSymptoms (used to calculate match score)

class _DiseaseEntry {
  final String key;
  final String plant;
  final String displayName;
  final String severity;
  final String pathogenType;
  final String quickTip;
  final List<String> symptoms;

  const _DiseaseEntry({
    required this.key,
    required this.plant,
    required this.displayName,
    required this.severity,
    required this.pathogenType,
    required this.quickTip,
    required this.symptoms,
  });
}

const _diseaseMap = <_DiseaseEntry>[
  // ── Tomato ──────────────────────────────────────────────────
  _DiseaseEntry(
    key: 'Tomato___Early_blight',
    plant: 'Tomato',
    displayName: 'Early Blight',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply copper-based fungicide. Remove lower infected leaves.',
    symptoms: ['Brown patches', 'Yellow halo', 'Older leaves affected', 'Circular rings'],
  ),
  _DiseaseEntry(
    key: 'Tomato___Late_blight',
    plant: 'Tomato',
    displayName: 'Late Blight',
    severity: 'Severe',
    pathogenType: 'Fungal',
    quickTip: 'Remove infected parts immediately. Apply Bordeaux mixture.',
    symptoms: ['Brown patches', 'Water-soaked lesions', 'White mould underside', 'Rapid spread'],
  ),
  _DiseaseEntry(
    key: 'Tomato___Bacterial_spot',
    plant: 'Tomato',
    displayName: 'Bacterial Spot',
    severity: 'Moderate',
    pathogenType: 'Bacterial',
    quickTip: 'Apply copper bactericide. Disinfect tools with 70% alcohol.',
    symptoms: ['Black lesions', 'Yellow halo', 'Water-soaked lesions', 'Small dark spots'],
  ),
  _DiseaseEntry(
    key: 'Tomato___Tomato_Yellow_Leaf_Curl_Virus',
    plant: 'Tomato',
    displayName: 'Yellow Leaf Curl Virus',
    severity: 'Severe',
    pathogenType: 'Viral',
    quickTip: 'No cure. Remove infected plants. Control whiteflies with neem oil.',
    symptoms: ['Curling leaves', 'Yellow spots', 'Stunted growth', 'Upward curl'],
  ),
  _DiseaseEntry(
    key: 'Tomato___Spider_mites Two-spotted_spider_mite',
    plant: 'Tomato',
    displayName: 'Spider Mites',
    severity: 'Moderate',
    pathogenType: 'Pest',
    quickTip: 'Spray neem oil on leaf undersides. Increase humidity.',
    symptoms: ['Yellow spots', 'Bronzing', 'Fine webbing', 'Pale stippling'],
  ),
  _DiseaseEntry(
    key: 'Tomato___Leaf_Mold',
    plant: 'Tomato',
    displayName: 'Leaf Mold',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Improve ventilation. Apply chlorothalonil fungicide.',
    symptoms: ['Yellow spots', 'White powder', 'Velvety underside', 'Pale green spots'],
  ),
  _DiseaseEntry(
    key: 'Tomato___Septoria_leaf_spot',
    plant: 'Tomato',
    displayName: 'Septoria Leaf Spot',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Remove infected leaves. Apply mancozeb fungicide.',
    symptoms: ['Brown patches', 'Small circular spots', 'Yellow halo', 'Older leaves affected'],
  ),
  _DiseaseEntry(
    key: 'Tomato___Target_Spot',
    plant: 'Tomato',
    displayName: 'Target Spot',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply copper fungicide. Improve air circulation.',
    symptoms: ['Brown patches', 'Circular rings', 'Yellow halo', 'Concentric rings'],
  ),
  _DiseaseEntry(
    key: 'Tomato___Tomato_mosaic_virus',
    plant: 'Tomato',
    displayName: 'Mosaic Virus',
    severity: 'Severe',
    pathogenType: 'Viral',
    quickTip: 'No cure. Remove infected plants. Disinfect tools.',
    symptoms: ['Yellow spots', 'Mottled colour', 'Distorted leaves', 'Stunted growth'],
  ),
  _DiseaseEntry(
    key: 'Tomato___healthy',
    plant: 'Tomato',
    displayName: 'Healthy Plant',
    severity: 'None',
    pathogenType: 'None',
    quickTip: 'Your plant looks fine! Continue regular care and monitoring.',
    symptoms: ['No visible symptoms', 'Green healthy leaves'],
  ),

  // ── Corn ────────────────────────────────────────────────────
  _DiseaseEntry(
    key: 'Corn_(maize)___Common_rust_',
    plant: 'Corn',
    displayName: 'Common Rust',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply propiconazole fungicide early. Plant resistant hybrids.',
    symptoms: ['Brown patches', 'Orange pustules', 'Powdery surface', 'Both leaf sides'],
  ),
  _DiseaseEntry(
    key: 'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot',
    plant: 'Corn',
    displayName: 'Gray Leaf Spot',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply strobilurin fungicide. Improve air circulation.',
    symptoms: ['Brown patches', 'Rectangular lesions', 'Grey colour', 'Wilting'],
  ),
  _DiseaseEntry(
    key: 'Corn_(maize)___Northern_Leaf_Blight',
    plant: 'Corn',
    displayName: 'Northern Leaf Blight',
    severity: 'Severe',
    pathogenType: 'Fungal',
    quickTip: 'Apply fungicide at early stage. Use resistant varieties.',
    symptoms: ['Brown patches', 'Long cigar-shaped lesions', 'Grey-green colour', 'Wilting'],
  ),
  _DiseaseEntry(
    key: 'Corn_(maize)___healthy',
    plant: 'Corn',
    displayName: 'Healthy Plant',
    severity: 'None',
    pathogenType: 'None',
    quickTip: 'Your corn plant looks healthy! Continue regular care.',
    symptoms: ['No visible symptoms', 'Green healthy leaves'],
  ),

  // ── Potato ──────────────────────────────────────────────────
  _DiseaseEntry(
    key: 'Potato___Early_blight',
    plant: 'Potato',
    displayName: 'Early Blight',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply mancozeb or chlorothalonil. Remove infected leaves.',
    symptoms: ['Brown patches', 'Circular rings', 'Yellow halo', 'Older leaves affected'],
  ),
  _DiseaseEntry(
    key: 'Potato___Late_blight',
    plant: 'Potato',
    displayName: 'Late Blight',
    severity: 'Severe',
    pathogenType: 'Fungal',
    quickTip: 'Apply copper fungicide immediately. Destroy infected plants.',
    symptoms: ['Brown patches', 'Water-soaked lesions', 'White mould underside', 'Rapid spread'],
  ),
  _DiseaseEntry(
    key: 'Potato___healthy',
    plant: 'Potato',
    displayName: 'Healthy Plant',
    severity: 'None',
    pathogenType: 'None',
    quickTip: 'Your potato plant looks healthy! Continue regular care.',
    symptoms: ['No visible symptoms', 'Green healthy leaves'],
  ),

  // ── Apple ───────────────────────────────────────────────────
  _DiseaseEntry(
    key: 'Apple___Apple_scab',
    plant: 'Apple',
    displayName: 'Apple Scab',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply mancozeb before rain. Remove fallen leaves.',
    symptoms: ['Black lesions', 'Brown patches', 'Velvety spots', 'Leaf curl'],
  ),
  _DiseaseEntry(
    key: 'Apple___Black_rot',
    plant: 'Apple',
    displayName: 'Black Rot',
    severity: 'Severe',
    pathogenType: 'Fungal',
    quickTip: 'Prune infected branches. Apply captan fungicide.',
    symptoms: ['Black lesions', 'Brown patches', 'Circular rings', 'Wilting'],
  ),
  _DiseaseEntry(
    key: 'Apple___Cedar_apple_rust',
    plant: 'Apple',
    displayName: 'Cedar Apple Rust',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply myclobutanil fungicide. Remove nearby cedar trees.',
    symptoms: ['Yellow spots', 'Orange pustules', 'Yellow halo', 'Upper leaf spots'],
  ),

  // ── Grape ───────────────────────────────────────────────────
  _DiseaseEntry(
    key: 'Grape___Black_rot',
    plant: 'Grape',
    displayName: 'Black Rot',
    severity: 'Severe',
    pathogenType: 'Fungal',
    quickTip: 'Apply mancozeb. Remove mummified fruit and infected canes.',
    symptoms: ['Black lesions', 'Brown patches', 'Circular rings', 'Wilting'],
  ),
  _DiseaseEntry(
    key: 'Grape___Esca_(Black_Measles)',
    plant: 'Grape',
    displayName: 'Black Measles (Esca)',
    severity: 'Severe',
    pathogenType: 'Fungal',
    quickTip: 'No effective cure. Prune infected wood. Seal wounds.',
    symptoms: ['Yellow spots', 'Brown patches', 'Wilting', 'Interveinal chlorosis'],
  ),
  _DiseaseEntry(
    key: 'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)',
    plant: 'Grape',
    displayName: 'Leaf Blight',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply copper fungicide. Improve canopy ventilation.',
    symptoms: ['Brown patches', 'Black lesions', 'Irregular spots', 'Leaf drop'],
  ),

  // ── Strawberry ──────────────────────────────────────────────
  _DiseaseEntry(
    key: 'Strawberry___Leaf_scorch',
    plant: 'Strawberry',
    displayName: 'Leaf Scorch',
    severity: 'Moderate',
    pathogenType: 'Fungal',
    quickTip: 'Apply captan fungicide. Remove infected leaves.',
    symptoms: ['Brown patches', 'Purple spots', 'Leaf edges brown', 'Wilting'],
  ),

  // ── Peach ───────────────────────────────────────────────────
  _DiseaseEntry(
    key: 'Peach___Bacterial_spot',
    plant: 'Peach',
    displayName: 'Bacterial Spot',
    severity: 'Moderate',
    pathogenType: 'Bacterial',
    quickTip: 'Apply copper bactericide. Avoid overhead irrigation.',
    symptoms: ['Black lesions', 'Yellow halo', 'Water-soaked lesions', 'Small dark spots'],
  ),

  // ── Orange ──────────────────────────────────────────────────
  _DiseaseEntry(
    key: 'Orange___Haunglongbing_(Citrus_greening)',
    plant: 'Orange',
    displayName: 'Citrus Greening (HLB)',
    severity: 'Severe',
    pathogenType: 'Bacterial',
    quickTip: 'No cure. Remove infected trees. Control psyllid insects.',
    symptoms: ['Yellow spots', 'Mottled colour', 'Stunted growth', 'Asymmetric yellowing'],
  ),
];

// ── Symptom definitions ─────────────────────────────────────────

class _Symptom {
  final String label;
  final IconData icon;
  final Color color;
  const _Symptom(this.label, this.icon, this.color);
}

const _allSymptoms = <_Symptom>[
  _Symptom('Yellow spots',       Icons.circle_outlined,        Color(0xFFF9A825)),
  _Symptom('Brown patches',      Icons.crop_square_outlined,   Color(0xFF6D4C41)),
  _Symptom('Black lesions',      Icons.lens_outlined,          Color(0xFF212121)),
  _Symptom('White powder',       Icons.blur_on_outlined,       Color(0xFF9E9E9E)),
  _Symptom('Curling leaves',     Icons.loop_rounded,           Color(0xFFD32F2F)),
  _Symptom('Wilting',            Icons.trending_down_rounded,  Color(0xFF558B2F)),
  _Symptom('Water-soaked lesions', Icons.water_drop_outlined,  Color(0xFF1565C0)),
  _Symptom('Stunted growth',     Icons.height_rounded,         Color(0xFF6A1B9A)),
  _Symptom('Yellow halo',        Icons.circle_outlined,        Color(0xFFFFB300)),
  _Symptom('Circular rings',     Icons.radio_button_unchecked, Color(0xFF795548)),
  _Symptom('Rapid spread',       Icons.open_in_full_rounded,   Color(0xFFE53935)),
  _Symptom('Older leaves affected', Icons.arrow_downward_rounded, Color(0xFF388E3C)),
];

// ── Plant list ──────────────────────────────────────────────────

const _plants = <Map<String, String>>[
  {'name': 'Tomato',     'emoji': '🍅'},
  {'name': 'Corn',       'emoji': '🌽'},
  {'name': 'Potato',     'emoji': '🥔'},
  {'name': 'Apple',      'emoji': '🍎'},
  {'name': 'Grape',      'emoji': '🍇'},
  {'name': 'Strawberry', 'emoji': '🍓'},
  {'name': 'Peach',      'emoji': '🍑'},
  {'name': 'Orange',     'emoji': '🍊'},
];

// ── Main screen ─────────────────────────────────────────────────

class DiagnoseScreen extends StatefulWidget {
  const DiagnoseScreen({super.key});

  @override
  State<DiagnoseScreen> createState() => _DiagnoseScreenState();
}

class _DiagnoseScreenState extends State<DiagnoseScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedPlant;
  final Set<String> _selectedSymptoms = {};
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ── Compute symptom-matched results ─────────────────────────
  List<Map<String, dynamic>> get _matchedDiseases {
    if (_selectedPlant == null && _selectedSymptoms.isEmpty) return [];

    final results = <Map<String, dynamic>>[];

    for (final disease in _diseaseMap) {
      // Filter by plant if selected
      if (_selectedPlant != null && disease.plant != _selectedPlant) continue;

      // Calculate match score
      int matched = 0;
      if (_selectedSymptoms.isNotEmpty) {
        for (final symptom in _selectedSymptoms) {
          if (disease.symptoms.any((s) =>
              s.toLowerCase().contains(symptom.toLowerCase()) ||
              symptom.toLowerCase().contains(s.toLowerCase()))) {
            matched++;
          }
        }
        if (matched == 0) continue; // Skip diseases with no symptom match
      }

      final score = _selectedSymptoms.isEmpty
          ? 0.5
          : matched / _selectedSymptoms.length;

      results.add({
        'disease': disease,
        'score': score,
        'matched': matched,
      });
    }

    // Sort by score descending, healthy last
    results.sort((a, b) {
      final da = a['disease'] as _DiseaseEntry;
      final db = b['disease'] as _DiseaseEntry;
      if (da.pathogenType == 'None' && db.pathogenType != 'None') return 1;
      if (db.pathogenType == 'None' && da.pathogenType != 'None') return -1;
      return (b['score'] as double).compareTo(a['score'] as double);
    });

    return results.take(5).toList();
  }

  bool get _hasSelections =>
      _selectedPlant != null || _selectedSymptoms.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final results = _matchedDiseases;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Symptom Checker',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          if (_hasSelections)
            TextButton(
              onPressed: () => setState(() {
                _selectedPlant = null;
                _selectedSymptoms.clear();
              }),
              child: const Text(
                'Reset',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // ── Hero intro ─────────────────────────────────────
          SliverToBoxAdapter(
            child: _buildHeroCard(),
          ),

          // ── Step 1: Plant selection ────────────────────────
          SliverToBoxAdapter(
            child: _buildStepHeader(
              step: '1',
              title: 'Which plant?',
              subtitle: 'Select to narrow results',
            ),
          ),
          SliverToBoxAdapter(
            child: _buildPlantRow(),
          ),

          // ── Step 2: Symptom selection ──────────────────────
          SliverToBoxAdapter(
            child: _buildStepHeader(
              step: '2',
              title: 'What do you see?',
              subtitle: 'Select all visible symptoms',
            ),
          ),
          SliverToBoxAdapter(
            child: _buildSymptomGrid(),
          ),

          // ── Results ────────────────────────────────────────
          if (_hasSelections) ...[
            SliverToBoxAdapter(
              child: _buildResultsHeader(results.length),
            ),
            if (results.isEmpty)
              SliverToBoxAdapter(child: _buildNoResults())
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _DiseaseResultCard(
                    entry: results[i]['disease'] as _DiseaseEntry,
                    score: results[i]['score'] as double,
                    matched: results[i]['matched'] as int,
                    totalSymptoms: _selectedSymptoms.length,
                    selectedPlant: _selectedPlant,
                    selectedSymptoms: _selectedSymptoms.toList(),
                  ),
                  childCount: results.length,
                ),
              ),
          ],

          // ── Camera CTA ─────────────────────────────────────
          SliverToBoxAdapter(
            child: _buildCameraCta(),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
    );
  }

  // ── Hero card ────────────────────────────────────────────────

  Widget _buildHeroCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.75),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.biotech_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Symptom-based diagnosis',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'No camera needed — describe what you see and get instant disease matches from our knowledge base.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Step header ──────────────────────────────────────────────

  Widget _buildStepHeader({
    required String step,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMid,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Plant row ────────────────────────────────────────────────

  Widget _buildPlantRow() {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _plants.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final plant = _plants[i];
          final name = plant['name']!;
          final isSelected = _selectedPlant == name;
          return GestureDetector(
            onTap: () => setState(() =>
                _selectedPlant = isSelected ? null : name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 72,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.08)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.divider,
                  width: isSelected ? 1.5 : 0.8,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    plant['emoji']!,
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textDark,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Symptom grid ─────────────────────────────────────────────

  Widget _buildSymptomGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _allSymptoms.map((s) {
          final isSelected = _selectedSymptoms.contains(s.label);
          return GestureDetector(
            onTap: () => setState(() => isSelected
                ? _selectedSymptoms.remove(s.label)
                : _selectedSymptoms.add(s.label)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? s.color.withOpacity(0.10)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected ? s.color : AppColors.divider,
                  width: isSelected ? 1.5 : 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    s.icon,
                    size: 13,
                    color: isSelected ? s.color : AppColors.textMid,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    s.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected ? s.color : AppColors.textMid,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Results header ───────────────────────────────────────────

  Widget _buildResultsHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
      child: Row(
        children: [
          const Icon(Icons.analytics_outlined,
              color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          const Text(
            'Possible conditions',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const Spacer(),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count found',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── No results ───────────────────────────────────────────────

  Widget _buildNoResults() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.amber.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search_off_rounded,
                color: AppColors.amber, size: 36),
          ),
          const SizedBox(height: 12),
          const Text(
            'No matches found',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try selecting fewer symptoms or a different plant. Or use the camera for AI detection.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMid,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Camera CTA ───────────────────────────────────────────────

  Widget _buildCameraCta() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.photo_camera_outlined,
                  color: AppColors.primary, size: 16),
              SizedBox(width: 8),
              Text(
                'Want a more accurate result?',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Use the CNN camera scan for 93% accuracy with MobileNetV2 AI detection.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMid,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ScanScreen(
                        preSelectedPlant: _selectedPlant,
                        preSelectedSymptoms:
                            _selectedSymptoms.toList(),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.document_scanner_outlined,
                      size: 18),
                  label: Text(
                    _selectedPlant != null
                        ? 'Scan $_selectedPlant leaf'
                        : 'Scan a leaf',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ScanScreen(
                        preSelectedPlant: _selectedPlant,
                        preSelectedSymptoms:
                            _selectedSymptoms.toList(),
                        openGallery: true,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.photo_library_outlined,
                      size: 16),
                  label: const Text('Gallery'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Disease result card ─────────────────────────────────────────

class _DiseaseResultCard extends StatefulWidget {
  final _DiseaseEntry entry;
  final double score;
  final int matched;
  final int totalSymptoms;
  final String? selectedPlant;
  final List<String> selectedSymptoms;

  const _DiseaseResultCard({
    required this.entry,
    required this.score,
    required this.matched,
    required this.totalSymptoms,
    required this.selectedPlant,
    required this.selectedSymptoms,
  });

  @override
  State<_DiseaseResultCard> createState() => _DiseaseResultCardState();
}

class _DiseaseResultCardState extends State<_DiseaseResultCard> {
  bool _expanded = false;

  Color get _severityColor {
    switch (widget.entry.severity) {
      case 'Severe':
        return AppColors.red;
      case 'Moderate':
        return AppColors.amber;
      default:
        return AppColors.teal;
    }
  }

  Color get _matchColor {
    if (widget.score >= 0.7) return AppColors.red;
    if (widget.score >= 0.4) return AppColors.amber;
    return AppColors.teal;
  }

  String get _matchLabel {
    if (widget.totalSymptoms == 0) return 'Possible';
    if (widget.score >= 0.7) return 'High match';
    if (widget.score >= 0.4) return 'Moderate match';
    return 'Low match';
  }

  @override
  Widget build(BuildContext context) {
    final isHealthy = widget.entry.pathogenType == 'None';

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.totalSymptoms > 0 && widget.score >= 0.7
                ? _matchColor.withOpacity(0.3)
                : AppColors.divider,
            width: widget.score >= 0.7 ? 1.2 : 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Card header ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Disease icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isHealthy
                              ? AppColors.teal.withOpacity(0.10)
                              : _severityColor.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isHealthy
                              ? Icons.check_circle_outline_rounded
                              : Icons.pest_control_rounded,
                          color: isHealthy
                              ? AppColors.teal
                              : _severityColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.entry.displayName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.entry.plant,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMid,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Match badge
                      if (widget.totalSymptoms > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _matchColor.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _matchLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _matchColor,
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textMid,
                        size: 20,
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ── Tags row ──────────────────────────────
                  Row(
                    children: [
                      if (widget.entry.pathogenType != 'None') ...[
                        _Tag(
                          label: widget.entry.pathogenType,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (widget.entry.severity != 'None')
                        _Tag(
                          label: widget.entry.severity,
                          color: _severityColor,
                        ),
                      const Spacer(),
                      // Symptom match count
                      if (widget.totalSymptoms > 0)
                        Text(
                          '${widget.matched}/${widget.totalSymptoms} symptoms',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textMid,
                          ),
                        ),
                    ],
                  ),

                  // ── Match bar ─────────────────────────────
                  if (widget.totalSymptoms > 0) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: widget.score,
                        minHeight: 5,
                        backgroundColor: AppColors.divider,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(_matchColor),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ── Expanded detail ──────────────────────────────
            if (_expanded) ...[
              Container(
                height: 0.8,
                color: AppColors.divider,
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick tip
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.15)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb_outline_rounded,
                              color: AppColors.primary, size: 15),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.entry.quickTip,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMid,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Scan to confirm button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ScanScreen(
                              preSelectedPlant: widget.selectedPlant ??
                                  widget.entry.plant,
                              preSelectedSymptoms:
                                  widget.selectedSymptoms,
                            ),
                          ),
                        ),
                        icon: const Icon(
                            Icons.document_scanner_outlined,
                            size: 16),
                        label: Text(
                          'Scan ${widget.entry.plant} leaf to confirm',
                        ),
                        style: ElevatedButton.styleFrom(
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          textStyle: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Tag chip ────────────────────────────────────────────────────

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}