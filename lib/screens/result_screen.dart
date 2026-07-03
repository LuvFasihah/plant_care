import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../logic/journal_cubit.dart';


// ── Extended disease knowledge ─────────────────────────────────

class DiseaseDetail {
  final String displayName;
  final String plant;
  final String pathogenType;
  final String severity;
  final bool isHealthy;
  final String description;
  final String howItSpreads;
  final List<String> treatmentSteps;
  final List<String> preventionTips;
  final List<Map<String, dynamic>> recommendations;

  const DiseaseDetail({
    required this.displayName,
    required this.plant,
    required this.pathogenType,
    required this.severity,
    required this.isHealthy,
    required this.description,
    required this.howItSpreads,
    required this.treatmentSteps,
    required this.preventionTips,
    required this.recommendations,
  });
}

// ── Knowledge base ─────────────────────────────────────────────

const _fungicideRecs = [
  {'type': 'Knowledge-Based', 'weight': '50%',
   'treatment': 'Apply copper-based fungicide every 7–10 days. Remove and destroy infected leaves.',
   'icon': Icons.science_outlined, 'color': 0xFF2E7D32},
  {'type': 'Content-Based', 'weight': '30%',
   'treatment': 'Neem oil spray (organic) — mix 2ml per litre of water. Apply in the evening.',
   'icon': Icons.spa_outlined, 'color': 0xFF00796B},
  {'type': 'Popularity-Based', 'weight': '20%',
   'treatment': 'Improve air circulation, avoid overhead watering, rotate crops next season.',
   'icon': Icons.air_outlined, 'color': 0xFF5D4037},
];

const _bacterialRecs = [
  {'type': 'Knowledge-Based', 'weight': '50%',
   'treatment': 'Apply copper-based bactericide. Remove infected plant parts immediately.',
   'icon': Icons.science_outlined, 'color': 0xFF2E7D32},
  {'type': 'Content-Based', 'weight': '30%',
   'treatment': 'Use Bacillus subtilis (organic bio-fungicide) as a preventive spray.',
   'icon': Icons.spa_outlined, 'color': 0xFF00796B},
  {'type': 'Popularity-Based', 'weight': '20%',
   'treatment': 'Disinfect tools with 70% alcohol. Avoid working with wet plants.',
   'icon': Icons.cut_outlined, 'color': 0xFF5D4037},
];

const _viralRecs = [
  {'type': 'Knowledge-Based', 'weight': '50%',
   'treatment': 'No cure for viral infections. Remove and destroy infected plants immediately.',
   'icon': Icons.delete_outline, 'color': 0xFFD32F2F},
  {'type': 'Content-Based', 'weight': '30%',
   'treatment': 'Control whitefly/aphid vectors with insecticidal soap or neem oil spray.',
   'icon': Icons.spa_outlined, 'color': 0xFF00796B},
  {'type': 'Popularity-Based', 'weight': '20%',
   'treatment': 'Use reflective mulch to deter insects. Plant virus-resistant varieties next season.',
   'icon': Icons.shield_outlined, 'color': 0xFF5D4037},
];

const _miteRecs = [
  {'type': 'Knowledge-Based', 'weight': '50%',
   'treatment': 'Apply miticide (abamectin or bifenazate). Spray both sides of leaves thoroughly.',
   'icon': Icons.science_outlined, 'color': 0xFF2E7D32},
  {'type': 'Content-Based', 'weight': '30%',
   'treatment': 'Neem oil or insecticidal soap — effective organic miticide. Repeat weekly.',
   'icon': Icons.spa_outlined, 'color': 0xFF00796B},
  {'type': 'Popularity-Based', 'weight': '20%',
   'treatment': 'Increase humidity around plants. Introduce predatory mites as biocontrol.',
   'icon': Icons.water_drop_outlined, 'color': 0xFF5D4037},
];

const _healthyRecs = [
  {'type': 'Knowledge-Based', 'weight': '50%',
   'treatment': 'No treatment needed. Continue regular watering and fertilising.',
   'icon': Icons.check_circle_outline, 'color': 0xFF00796B},
  {'type': 'Content-Based', 'weight': '30%',
   'treatment': 'Monitor weekly for early symptoms. Remove any yellowing leaves promptly.',
   'icon': Icons.visibility_outlined, 'color': 0xFF2E7D32},
  {'type': 'Popularity-Based', 'weight': '20%',
   'treatment': 'Apply organic compost monthly to maintain soil health and plant immunity.',
   'icon': Icons.spa_outlined, 'color': 0xFF5D4037},
];

final Map<String, DiseaseDetail> diseaseKnowledgeBase = {
  'Tomato___Late_blight': DiseaseDetail(
    displayName: 'Late Blight',
    plant: 'Tomato',
    pathogenType: 'Fungal',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Late blight is one of the most destructive tomato diseases, caused by the oomycete Phytophthora infestans. It appears as dark, water-soaked lesions on leaves that quickly turn brown and papery, often with a white mouldy growth on the underside in humid conditions.',
    howItSpreads:
        'Spreads rapidly through airborne spores in cool, wet conditions (15–20°C). High humidity above 85% and extended leaf wetness (6–24 hours) accelerate infection. Spores can travel long distances by wind.',
    treatmentSteps: [
      'Remove and bag all infected leaves and stems immediately — do not compost',
      'Apply copper-based fungicide (e.g. Bordeaux mixture) to all plant surfaces',
      'Repeat fungicide application every 7–10 days or after rain',
      'Stake plants to improve airflow and reduce leaf wetness',
      'Water at the base only — avoid wetting the foliage',
      'Monitor remaining plants daily for new symptoms',
    ],
    preventionTips: [
      'Choose blight-resistant tomato varieties for next season',
      'Rotate crops — avoid planting tomatoes or potatoes in the same spot for 3 years',
      'Apply preventive fungicide spray at the start of humid seasons',
      'Space plants adequately to promote air circulation',
      'Remove plant debris from the garden after harvest',
    ],
    recommendations: _fungicideRecs,
  ),

  'Tomato___Early_blight': DiseaseDetail(
    displayName: 'Early Blight',
    plant: 'Tomato',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Early blight is caused by the fungus Alternaria solani. It typically appears on older, lower leaves as brown or black spots with concentric rings forming a target-board pattern, often surrounded by yellow halos.',
    howItSpreads:
        'Spreads through infected soil, plant debris, and airborne spores. Warm temperatures (24–29°C) and high humidity favour rapid spread. Splashing water from rain or irrigation carries spores to nearby plants.',
    treatmentSteps: [
      'Remove infected lower leaves and dispose of them away from the garden',
      'Apply chlorothalonil or copper-based fungicide to affected plants',
      'Mulch around the base to prevent soil splash spreading spores',
      'Avoid overhead irrigation — water at ground level in the morning',
      'Repeat fungicide every 7–10 days during wet weather',
      'Fertilise adequately — stressed plants are more susceptible',
    ],
    preventionTips: [
      'Plant disease-resistant tomato varieties',
      'Rotate crops every 2–3 years to break the disease cycle',
      'Remove and destroy all plant debris at the end of the season',
      'Maintain healthy soil fertility with compost or balanced fertiliser',
      'Keep foliage dry by using drip irrigation',
    ],
    recommendations: _fungicideRecs,
  ),

  'Tomato___Bacterial_spot': DiseaseDetail(
    displayName: 'Bacterial Spot',
    plant: 'Tomato',
    pathogenType: 'Bacterial',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Bacterial spot is caused by Xanthomonas species. It produces small, dark, water-soaked spots on leaves, stems, and fruits. The spots may have yellow halos and can coalesce, causing large areas of leaf death and fruit blemishes.',
    howItSpreads:
        'Bacteria spread through rain splash, wind-driven rain, contaminated tools, and infected seeds. Warm, wet weather (24–30°C) with frequent rain accelerates spread. The bacteria enter through natural openings and wounds.',
    treatmentSteps: [
      'Apply copper-based bactericide combined with mancozeb immediately',
      'Remove heavily infected plant parts and dispose of them away from the garden',
      'Disinfect all tools with 70% alcohol or 10% bleach solution between plants',
      'Avoid working among plants when wet — this spreads bacteria rapidly',
      'Repeat copper spray every 7 days during wet conditions',
      'Reduce overhead irrigation and improve drainage',
    ],
    preventionTips: [
      'Use certified disease-free seeds or transplants',
      'Avoid working in the garden when plants are wet',
      'Rotate crops for at least 2 years',
      'Remove crop debris promptly after harvest',
      'Apply copper sprays preventively during high-risk wet periods',
    ],
    recommendations: _bacterialRecs,
  ),

  'Tomato___Tomato_Yellow_Leaf_Curl_Virus': DiseaseDetail(
    displayName: 'Yellow Leaf Curl Virus',
    plant: 'Tomato',
    pathogenType: 'Viral',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Tomato Yellow Leaf Curl Virus (TYLCV) is a devastating viral disease transmitted by whiteflies. Infected plants show upward curling and yellowing of leaves, stunted growth, and significantly reduced fruit set. There is no cure once a plant is infected.',
    howItSpreads:
        'Transmitted exclusively by the silverleaf whitefly (Bemisia tabaci). A single whitefly can acquire and spread the virus within minutes of feeding. The virus can persist in whitefly populations for weeks.',
    treatmentSteps: [
      'Remove and destroy infected plants immediately to prevent further spread',
      'Apply insecticide to control whitefly populations on remaining plants',
      'Use yellow sticky traps to monitor and reduce whitefly numbers',
      'Spray neem oil or insecticidal soap on the undersides of leaves',
      'Install fine mesh nets to physically exclude whiteflies',
      'Do not plant new tomatoes near infected areas',
    ],
    preventionTips: [
      'Plant TYLCV-resistant tomato varieties — most effective protection',
      'Use reflective silver mulch to deter whiteflies',
      'Inspect transplants carefully before planting',
      'Remove weeds around the garden — they harbour whiteflies',
      'Introduce natural whitefly predators such as Encarsia formosa',
    ],
    recommendations: _viralRecs,
  ),

  'Tomato___Spider_mites Two-spotted_spider_mite': DiseaseDetail(
    displayName: 'Spider Mites',
    plant: 'Tomato',
    pathogenType: 'Pest',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Two-spotted spider mites (Tetranychus urticae) are tiny arachnids that feed on plant cells. Infested leaves show stippling (tiny pale dots), bronzing, and fine webbing on the undersides. Severe infestations cause leaf drop and significant yield loss.',
    howItSpreads:
        'Spread by wind, contact between plants, contaminated tools, and clothing. Hot, dry conditions (above 27°C, low humidity) cause rapid population explosions. A single female can produce hundreds of eggs in her lifetime.',
    treatmentSteps: [
      'Spray the undersides of leaves thoroughly with water to dislodge mites',
      'Apply neem oil or insecticidal soap — ensure full leaf coverage on both sides',
      'Use abamectin or bifenazate miticide for severe infestations',
      'Repeat treatment every 5–7 days for 2–3 cycles to break the egg cycle',
      'Remove and dispose of heavily infested leaves',
      'Increase humidity around plants — mites thrive in dry conditions',
    ],
    preventionTips: [
      'Keep plants well-watered — stressed plants are more vulnerable',
      'Introduce predatory mites (Phytoseiidae family) as biocontrol',
      'Avoid broad-spectrum pesticides that kill natural predators',
      'Monitor leaf undersides regularly, especially in hot dry weather',
      'Remove crop debris to eliminate overwintering sites',
    ],
    recommendations: _miteRecs,
  ),

  'Tomato___Leaf_Mold': DiseaseDetail(
    displayName: 'Leaf Mold',
    plant: 'Tomato',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Leaf mold is caused by the fungus Passalora fulva (formerly Cladosporium fulvum). It appears as pale green or yellow spots on the upper leaf surface, with olive-green to greyish-brown velvety growth on the underside. Common in greenhouse and high-humidity environments.',
    howItSpreads:
        'Spreads through airborne spores in humid conditions (above 85% RH). The fungus thrives at temperatures between 22–25°C. Spores can survive on infected plant debris for months.',
    treatmentSteps: [
      'Improve ventilation to reduce humidity below 85%',
      'Remove and dispose of infected leaves immediately',
      'Apply copper-based or chlorothalonil fungicide',
      'Avoid wetting foliage when watering',
      'Space plants further apart to improve airflow',
      'Repeat fungicide every 7–10 days until symptoms stop spreading',
    ],
    preventionTips: [
      'Grow leaf mold-resistant tomato varieties',
      'Ensure good ventilation in greenhouses and polytunnels',
      'Water early in the morning so foliage dries quickly',
      'Remove all crop debris at end of season',
      'Disinfect greenhouse structures between seasons',
    ],
    recommendations: _fungicideRecs,
  ),

  'Tomato___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Tomato',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your tomato plant appears healthy with no visible signs of disease or pest damage. Healthy tomato leaves are deep green, firm, and free from spots, lesions, or discolouration.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering — tomatoes need consistent moisture',
      'Fertilise with a balanced NPK fertiliser every 2–3 weeks',
      'Check for early symptoms weekly, especially under the leaves',
      'Stake or cage the plant for support as it grows',
    ],
    preventionTips: [
      'Water at the base to keep foliage dry',
      'Mulch around the base to retain moisture and prevent soil splash',
      'Remove suckers regularly to improve airflow',
      'Inspect for pests such as aphids and whiteflies weekly',
      'Rotate crops each season to prevent soil-borne diseases',
    ],
    recommendations: _healthyRecs,
  ),

  'Potato___Late_blight': DiseaseDetail(
    displayName: 'Late Blight',
    plant: 'Potato',
    pathogenType: 'Fungal',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Potato late blight, caused by Phytophthora infestans, is one of the most devastating crop diseases in history. Dark brown lesions appear on leaves with a water-soaked border, often with white fungal growth underneath in humid conditions.',
    howItSpreads:
        'Spreads rapidly through airborne sporangia in cool (10–20°C), moist weather. Rain and overhead irrigation spread spores from leaves to tubers. Infected tubers serve as the primary source of infection in subsequent seasons.',
    treatmentSteps: [
      'Apply preventive fungicide (mancozeb or chlorothalonil) before symptoms appear',
      'Remove all infected plant material and bag it — do not compost',
      'Switch to a curative fungicide (metalaxyl or cymoxanil) if infection has started',
      'Hill up soil around stems to protect tubers from spores washing down',
      'Harvest tubers early if disease is severe',
      'Allow tubers to dry before storage — check for rot',
    ],
    preventionTips: [
      'Plant certified disease-free seed potatoes',
      'Choose blight-resistant varieties for your region',
      'Avoid planting near infected fields or volunteer potato plants',
      'Rotate crops — do not plant potatoes in the same location for 3–4 years',
      'Apply preventive fungicide spray when conditions favour blight',
    ],
    recommendations: _fungicideRecs,
  ),

  'Corn_(maize)___Common_rust_': DiseaseDetail(
    displayName: 'Common Rust',
    plant: 'Corn',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Common rust of corn is caused by Puccinia sorghi. It appears as small, circular to elongate, powdery, brick-red to dark brown pustules (uredia) scattered on both leaf surfaces. Severe infections can cause premature leaf death and yield loss.',
    howItSpreads:
        'Spreads through airborne urediniospores that can travel hundreds of kilometres. Cool temperatures (16–23°C) and high humidity or dew promote infection. New crops are infected each season by spores from distant sources.',
    treatmentSteps: [
      'Apply triazole-based fungicide (propiconazole or tebuconazole) at early infection',
      'Scout fields regularly, especially when cool wet weather persists',
      'Apply fungicide before tasselling for best protection of yield',
      'Repeat application after 14 days if conditions remain favourable for rust',
      'Remove heavily infected plants to reduce spore load',
    ],
    preventionTips: [
      'Plant rust-resistant corn hybrids — most effective strategy',
      'Plant early to avoid peak rust pressure periods',
      'Maintain adequate plant spacing for good air circulation',
      'Monitor weather forecasts — apply preventive fungicide before rain events',
      'Rotate with non-host crops to reduce local spore populations',
    ],
    recommendations: _fungicideRecs,
  ),

  'Apple___Apple_scab': DiseaseDetail(
    displayName: 'Apple Scab',
    plant: 'Apple',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Apple scab is caused by the fungus Venturia inaequalis. It produces olive-green to black velvety spots on leaves and fruit. Infected leaves may curl and drop prematurely. Scabbed fruit has corky, cracked lesions and is unmarketable.',
    howItSpreads:
        'Primary infection comes from ascospores released from infected leaf debris in spring during wet weather. Secondary spread is through conidia (asexual spores) produced on infected leaves and fruit throughout the growing season.',
    treatmentSteps: [
      'Apply protective fungicide (mancozeb, captan) before and after rain events',
      'Remove and destroy all fallen leaves in autumn — this eliminates overwintering spores',
      'Prune trees to open the canopy and improve air circulation and spray coverage',
      'Apply lime sulphur during dormancy to kill overwintering spores on bark',
      'Switch to systemic fungicide (myclobutanil) if infection has occurred',
    ],
    preventionTips: [
      'Plant scab-resistant apple varieties',
      'Rake and destroy fallen leaves every autumn without fail',
      'Prune to maintain an open tree structure for good airflow',
      'Apply protective fungicide programme from bud burst to cover shedding',
      'Avoid planting in low-lying, frost-prone areas with poor air drainage',
    ],
    recommendations: _fungicideRecs,
  ),

  'Orange___Haunglongbing_(Citrus_greening)': DiseaseDetail(
    displayName: 'Citrus Greening (HLB)',
    plant: 'Orange',
    pathogenType: 'Bacterial',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Huanglongbing (HLB), or citrus greening, is one of the most serious citrus diseases worldwide, caused by the bacterium Candidatus Liberibacter asiaticus. Infected trees show asymmetric yellowing of leaves (blotchy mottle), small lopsided fruit, and bitter taste. There is no cure.',
    howItSpreads:
        'Spread exclusively by the Asian citrus psyllid (Diaphorina citri). Infected psyllids transmit the bacterium while feeding on new growth. The disease can also spread through grafting with infected budwood.',
    treatmentSteps: [
      'Remove and destroy all confirmed infected trees immediately to protect nearby trees',
      'Control psyllid populations aggressively with systemic insecticides',
      'Apply foliar sprays of zinc, manganese, and other micronutrients to slow decline',
      'Implement a strict psyllid monitoring programme using yellow sticky traps',
      'Do not move plant material from affected areas',
      'Report suspected cases to your local agriculture department',
    ],
    preventionTips: [
      'Source certified psyllid-free planting material only',
      'Inspect new trees carefully before planting',
      'Establish psyllid monitoring around citrus orchards',
      'Create buffer zones around healthy orchards',
      'Never graft from trees with unknown disease status',
    ],
    recommendations: _bacterialRecs,
  ),
};

// ── Helper to get detail with fallback ────────────────────────

DiseaseDetail getDetail(String label, {
  required String displayName,
  required String plant,
  required String pathogenType,
  required String severity,
  required bool isHealthy,
  required List<Map<String, dynamic>> recommendations,
}) {
  return diseaseKnowledgeBase[label] ?? DiseaseDetail(
    displayName: displayName,
    plant: plant,
    pathogenType: pathogenType,
    severity: severity,
    isHealthy: isHealthy,
    description: isHealthy
        ? 'Your plant appears healthy with no visible signs of disease or pest damage.'
        : 'This disease affects $plant plants. Early detection and prompt treatment are key to preventing spread.',
    howItSpreads: isHealthy
        ? 'No disease detected.'
        : 'Spreads through airborne spores, water splash, or insect vectors. Monitor nearby plants carefully.',
    treatmentSteps: recommendations
        .map((r) => r['treatment'] as String)
        .toList(),
    preventionTips: [
      'Inspect plants regularly for early symptoms',
      'Maintain good air circulation by proper spacing',
      'Water at the base to keep foliage dry',
      'Remove and destroy infected plant material promptly',
      'Rotate crops each season',
    ],
    recommendations: recommendations,
  );
}

// ── Result Screen ──────────────────────────────────────────────

class ResultScreen extends StatefulWidget {
  final File? image;
  final String label;
  final double confidence;
  final List<Map<String, dynamic>> topPredictions; // [{label, confidence}]
  final DiseaseDetail detail;

  const ResultScreen({
    super.key,
    required this.image,
    required this.label,
    required this.confidence,
    required this.topPredictions,
    required this.detail,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saved = false;
  int _activeTab = 0; // 0=Overview 1=Treatment 2=Prevention

  DiseaseDetail get d => widget.detail;
  bool get isHealthy => d.isHealthy;
  Color get statusColor => isHealthy ? AppColors.teal : AppColors.red;

  // ── Pathogen colour ────────────────────────────────────────

  Color get pathogenColor {
    switch (d.pathogenType) {
      case 'Fungal':    return AppColors.amber;
      case 'Bacterial': return AppColors.red;
      case 'Viral':     return AppColors.red;
      case 'Pest':      return AppColors.brown;
      default:          return AppColors.teal;
    }
  }

  // ── Save to journal ────────────────────────────────────────

  Future<void> _saveToJournal() async {
    if (_saved) return;
    try {
      final record = ScanRecord(
        plant: d.plant,
        disease: widget.label,
        displayName: d.displayName,
        confidence: widget.confidence,
        pathogenType: d.pathogenType,
        severity: d.severity,
        isHealthy: isHealthy,
        imagePath: widget.image?.path ?? '',
        scannedAt: DateTime.now(),
      );
      context.read<JournalCubit>().addScan(record);
      final notificationService = context.read<NotificationService>();
      if (!isHealthy) {
        await notificationService.scheduleScanResultTreatment(
          plantName: d.plant,
          treatment: widget.label, // Passes the identified disease name or care action
          daysFromNow: 3,       // Remind them 3 days from today
          hour: 18,             // Reminds them at 6:00 PM (18:00)
          minute: 0,
        );
      }
      setState(() => _saved = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(
            children: [
            const Icon(Icons.check_circle_outline,
                color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text('${d.plant} saved to plant journal!'),
          ]),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ));
      }
    } catch (e) {
      debugPrint('❌ Save error: $e');
    }
  }

  // ── Build ──────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Scan result'),
        actions: [
          TextButton.icon(
            onPressed: _saved ? null : _saveToJournal,
            icon: Icon(
              _saved
                  ? Icons.check_circle_outline_rounded
                  : Icons.save_outlined,
              size: 18,
              color: Colors.white,
            ),
            label: Text(
              _saved ? 'Saved' : 'Save',
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageAndResult(),
            const SizedBox(height: 20),
            _buildTop3Predictions(),
            const SizedBox(height: 20),
            _buildTabBar(),
            const SizedBox(height: 16),
            if (_activeTab == 0) _buildOverviewTab(),
            if (_activeTab == 1) _buildTreatmentTab(),
            if (_activeTab == 2) _buildPreventionTab(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Image + detection result ───────────────────────────────

  Widget _buildImageAndResult() {
    return Column(
      children: [
        // Image
        if (widget.image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              widget.image!,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),

        const SizedBox(height: 14),

        // Detection card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: statusColor.withOpacity(0.25), width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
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
                          isHealthy
                              ? 'Plant is healthy'
                              : 'Disease detected',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textMid),
                        ),
                        Text(
                          d.displayName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Confidence bar
              Row(
                children: [
                  const Text('Confidence',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textMid)),
                  const Spacer(),
                  Text(
                    '${widget.confidence.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: widget.confidence / 100,
                  minHeight: 7,
                  backgroundColor: AppColors.divider,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    widget.confidence >= 80
                        ? AppColors.primary
                        : AppColors.amber,
                  ),
                ),
              ),

              // Low confidence warning
              if (widget.confidence < 60) ...[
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

              const SizedBox(height: 12),

              // Tags
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _Tag(d.plant, AppColors.primary),
                  if (d.pathogenType != 'None')
                    _Tag(d.pathogenType, pathogenColor),
                  if (d.severity != 'None')
                    _Tag(d.severity, statusColor),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Top 3 predictions ─────────────────────────────────────

  Widget _buildTop3Predictions() {
    if (widget.topPredictions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Top predictions',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Model confidence across top 3 matches',
          style: TextStyle(fontSize: 12, color: AppColors.textMid),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 0.8),
          ),
          child: Column(
            children: widget.topPredictions
                .asMap()
                .entries
                .map((e) {
              final i = e.key;
              final pred = e.value;
              final label = pred['label'] as String;
              final conf = pred['confidence'] as double;
              final isFirst = i == 0;
              final isLast =
                  i == widget.topPredictions.length - 1;

              // Parse display name from label
              final parts = label.split('___');
              final plantName =
                  parts[0].replaceAll('_', ' ').replaceAll(',', '');
              final diseaseName = parts.length > 1
                  ? parts[1]
                      .replaceAll('_', ' ')
                      .replaceAll('Two-spotted spider mite', 'Spider mites')
                  : 'Healthy';

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        // Rank badge
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isFirst
                                ? AppColors.primaryPale
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isFirst
                                    ? AppColors.primary
                                    : AppColors.textMid,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                diseaseName,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isFirst
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                plantName,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMid),
                              ),
                              const SizedBox(height: 5),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: conf / 100,
                                  minHeight: 5,
                                  backgroundColor: AppColors.divider,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(
                                    isFirst
                                        ? AppColors.primary
                                        : AppColors.textLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${conf.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isFirst
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: isFirst
                                ? AppColors.primary
                                : AppColors.textMid,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                        height: 1,
                        color: AppColors.divider,
                        indent: 54),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ── Tab bar ────────────────────────────────────────────────

  Widget _buildTabBar() {
    final tabs = ['Overview', 'Treatment', 'Prevention'];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: tabs.asMap().entries.map((e) {
          final isActive = _activeTab == e.key;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  e.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isActive
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: isActive
                        ? Colors.white
                        : AppColors.textMid,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Overview tab ───────────────────────────────────────────

  Widget _buildOverviewTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Description
        _SectionCard(
          icon: Icons.info_outline_rounded,
          iconColor: AppColors.primary,
          title: 'About this disease',
          child: Text(
            d.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMid,
              height: 1.6,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // How it spreads
        if (!isHealthy)
          _SectionCard(
            icon: Icons.air_outlined,
            iconColor: AppColors.amber,
            title: 'How it spreads',
            child: Text(
              d.howItSpreads,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMid,
                height: 1.6,
              ),
            ),
          ),

        if (!isHealthy) const SizedBox(height: 12),

        // Recommendations
        _SectionCard(
          icon: Icons.recommend_outlined,
          iconColor: AppColors.primary,
          title:
              'Personalised recommendations\n· Multi-model fusion: 50% knowledge · 30% content · 20% popularity',
          titleSize: 13,
          child: Column(
            children: d.recommendations.asMap().entries.map((e) {
              final rec = e.value;
              final color = Color(rec['color'] as int);
              return Padding(
                padding: EdgeInsets.only(
                    top: e.key == 0 ? 0 : 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                          rec['icon'] as IconData,
                          color: color,
                          size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(rec['type'] as String,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMid)),
                              const Spacer(),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2),
                                decoration: BoxDecoration(
                                  color:
                                      color.withOpacity(0.10),
                                  borderRadius:
                                      BorderRadius.circular(6),
                                ),
                                child: Text(rec['weight'] as String,
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight:
                                            FontWeight.w700,
                                        color: color)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(rec['treatment'] as String,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textDark,
                                  height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ── Treatment tab ──────────────────────────────────────────

  Widget _buildTreatmentTab() {
    return _SectionCard(
      icon: Icons.medical_services_outlined,
      iconColor: AppColors.primary,
      title: 'Step-by-step treatment',
      child: Column(
        children: d.treatmentSteps.asMap().entries.map((e) {
          final step = e.key + 1;
          final text = e.value;
          final isLast = e.key == d.treatmentSteps.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step number
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '$step',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textDark,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Prevention tab ─────────────────────────────────────────

  Widget _buildPreventionTab() {
    return _SectionCard(
      icon: Icons.shield_outlined,
      iconColor: AppColors.teal,
      title: 'Prevention tips',
      child: Column(
        children: d.preventionTips.asMap().entries.map((e) {
          final text = e.value;
          final isLast = e.key == d.preventionTips.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.teal,
                    size: 13,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textDark,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Helper widgets ─────────────────────────────────────────────

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color),
        ),
      );
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final double titleSize;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.titleSize = 14,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
