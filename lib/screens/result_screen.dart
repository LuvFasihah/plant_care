import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/recommendation_engine.dart';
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
  });
}

// ── Knowledge base ─────────────────────────────────────────────
// NOTE: Recommendation text/scoring is no longer hardcoded here.
// It is generated live by HybridRecommendationEngine, which reads
// from the `recommendation_pool` sqflite table (seeded from
// assets/data/recommendation_pool.csv). See _buildOverviewTab().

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
  ),

  'Apple___Black_rot': DiseaseDetail(
    displayName: 'Black Rot',
    plant: 'Apple',
    pathogenType: 'Fungal',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Black rot is caused by the fungus Botryosphaeria obtusa (syn. Diplodia seriata). It produces purple leaf spots that turn brown with purple margins (frogeye leaf spot), circular fruit rot with concentric brown-black rings, and cankers on branches with dry, blistered bark.',
    howItSpreads:
        'The fungus survives winter in branch cankers and mummified fruit left on the tree. In wet weather, spores spread by wind and splashing rain, entering through natural openings or wounds. Trees weakened by cold injury or dead wood are especially vulnerable.',
    treatmentSteps: [
      'Prune out and destroy all cankered branches and mummified fruit',
      'Apply a protectant fungicide (captan or thiophanate-methyl) starting at bloom',
      'Repeat fungicide applications at regular intervals during wet weather',
      'Remove infected leaves and fruit promptly to reduce spore sources',
      'Prune out dead or fire-blight-damaged wood, which the fungus readily colonises',
      'Disinfect pruning tools between cuts',
    ],
    preventionTips: [
      'Remove mummified fruit and cankered wood every winter before spring growth',
      'Prune to improve airflow and reduce prolonged leaf wetness',
      'Avoid tree stress from cold injury, drought, or nutrient deficiency',
      'Apply preventive fungicide sprays during the apple scab spray programme',
      'Remove nearby dead wood from other trees that can harbour the fungus',
    ],
  ),

  'Apple___Cedar_apple_rust': DiseaseDetail(
    displayName: 'Cedar Apple Rust',
    plant: 'Apple',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Cedar apple rust is caused by Gymnosporangium juniperi-virginianae, a fungus that requires two hosts (apple and juniper/cedar) to complete its life cycle. Bright yellow-orange spots appear on the upper leaf surface, enlarging with concentric red bands, followed by tube-like structures on the underside.',
    howItSpreads:
        'In spring, rain-soaked galls on juniper or eastern red cedar produce gelatinous orange spore horns that release wind-blown spores infecting nearby apple leaves. Later in the season, spores from apple leaves are carried back to junipers, completing the two-year cycle.',
    treatmentSteps: [
      'Apply a protectant fungicide (myclobutanil, copper, or sulfur) from tight cluster through 14 days after petal fall',
      'Remove nearby juniper/cedar galls if practical, before they turn orange and gelatinous',
      'Rake and destroy fallen infected leaves',
      'Monitor susceptible varieties closely during wet spring weather',
      'Disinfect pruning tools with 70% alcohol between cuts',
    ],
    preventionTips: [
      'Plant rust-resistant apple varieties where available',
      'Avoid planting apple trees within 2–5 miles of eastern red cedar stands where feasible',
      'Remove galls from nearby ornamental junipers each early spring',
      'Space trees for good air circulation',
      'Monitor annually if junipers are present nearby, since rust needs both hosts',
    ],
  ),

  'Apple___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Apple',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your apple tree appears healthy with no visible signs of disease or pest damage. Healthy apple leaves are uniformly green, firm, and free of spots, cankers, or rust pustules.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue a regular watering schedule, especially during fruit development',
      'Fertilise annually based on soil test results',
      'Prune each dormant season to maintain airflow and light penetration',
      'Inspect leaves and fruit periodically for early signs of scab, rust, or rot',
    ],
    preventionTips: [
      'Maintain a preventive fungicide programme through the growing season if scab or rust is common locally',
      'Remove fallen leaves and mummified fruit each winter',
      'Avoid planting near known disease reservoirs (e.g. junipers for rust)',
      'Water at the base to keep foliage dry',
      'Monitor for pests such as aphids and codling moth',
    ],
  ),

  'Blueberry___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Blueberry',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your blueberry plant appears healthy with no visible signs of disease or pest damage. Healthy blueberry leaves are glossy green and free of spots, blight, or discolouration.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Maintain consistent soil moisture — blueberries have shallow roots',
      'Fertilise with an acid-forming fertiliser suited to blueberries (target soil pH 4.5–5.5)',
      'Mulch with pine bark or sawdust to retain moisture and suppress weeds',
      'Inspect regularly for early signs of mummy berry or leaf spot',
    ],
    preventionTips: [
      'Prune annually to maintain airflow through the canopy',
      'Test and amend soil pH regularly to keep it acidic',
      'Remove fallen leaves and mummified berries each season',
      'Avoid overhead irrigation late in the day',
      'Space bushes adequately at planting to reduce humidity buildup',
    ],
  ),

  'Cherry_(including_sour)___Powdery_mildew': DiseaseDetail(
    displayName: 'Powdery Mildew',
    plant: 'Cherry',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Powdery mildew in cherry is caused by the fungus Podosphaera clandestina. It appears as light, circular, powdery white patches on young leaves and shoots, which may curl, blister, and eventually drop. Fruit can also develop white, powdery colonies near harvest.',
    howItSpreads:
        'The fungus overwinters as small black fruiting bodies (chasmothecia) on bark and fallen debris. In spring, rain or irrigation releases spores that infect young, expanding leaves. Warm days with high humidity favour rapid spread.',
    treatmentSteps: [
      'Apply fungicide starting at petal fall and continuing through pit hardening',
      'Remove and destroy heavily infected shoots and leaves',
      'Improve air circulation by pruning dense canopy growth',
      'Avoid excessive nitrogen fertilisation, which promotes susceptible new growth',
      'Rotate fungicide classes to reduce resistance risk',
    ],
    preventionTips: [
      'Plant resistant or tolerant cherry varieties where available',
      'Prune to open the canopy and reduce humidity around leaves and fruit',
      'Avoid overhead irrigation late in the day',
      'Remove and destroy fallen leaves at season end to reduce overwintering spores',
      'Monitor young, expanding leaves closely in spring — they are most susceptible',
    ],
  ),

  'Cherry_(including_sour)___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Cherry',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your cherry tree appears healthy with no visible signs of disease or pest damage. Healthy cherry leaves are deep green and free from powdery growth, spots, or curling.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering, especially during fruit development',
      'Fertilise based on soil test results each spring',
      'Prune annually during dormancy to maintain airflow',
      'Monitor young leaves in spring for early signs of powdery mildew',
    ],
    preventionTips: [
      'Maintain good air circulation through regular pruning',
      'Avoid overhead irrigation late in the day',
      'Remove fallen leaves and fruit debris at season end',
      'Monitor for pests such as aphids and cherry fruit fly',
      'Avoid excess nitrogen fertiliser, which encourages susceptible new growth',
    ],
  ),

  'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot': DiseaseDetail(
    displayName: 'Gray Leaf Spot',
    plant: 'Corn',
    pathogenType: 'Fungal',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Gray leaf spot is caused by the fungus Cercospora zeae-maydis. Lesions begin as small tan pinpoints with a yellow halo, developing into long, narrow, rectangular tan-to-gray lesions that run parallel to leaf veins. Under heavy pressure entire leaves can blight.',
    howItSpreads:
        'The fungus survives winter in undecomposed corn residue on the soil surface. Warm (70–90°F), humid conditions with at least 12 hours of leaf wetness trigger spore production, which spreads by wind to lower leaves first, then upward.',
    treatmentSteps: [
      'Scout the lower canopy from just before to two weeks after tasseling',
      'Apply a foliar fungicide if disease is present on susceptible hybrids under high-risk conditions',
      'Prioritise fungicide use on susceptible hybrids in fields with heavy residue',
      'Avoid unnecessary treatment on resistant hybrids with low disease pressure',
    ],
    preventionTips: [
      'Plant resistant or tolerant corn hybrids where available',
      'Rotate away from corn for at least one season to reduce residue-borne inoculum',
      'Use tillage to bury and speed the breakdown of infected residue',
      'Avoid continuous no-till corn-on-corn in high-risk, humid regions',
      'Monitor fields with a history of gray leaf spot most closely',
    ],
  ),

  'Corn_(maize)___Northern_Leaf_Blight': DiseaseDetail(
    displayName: 'Northern Leaf Blight',
    plant: 'Corn',
    pathogenType: 'Fungal',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Northern leaf blight is caused by the fungus Exserohilum turcicum. It produces small, pale gray-green, cigar-shaped lesions that expand to 3–15cm long, turning tan with age. Severe infection before silking can cause significant yield loss.',
    howItSpreads:
        'The fungus overwinters as spores on infected corn residue. Warm, moist weather with 6–18 hours of leaf wetness and temperatures of 18–27°C triggers spore production, spread by wind and rain to lower leaves first.',
    treatmentSteps: [
      'Scout regularly from early vegetative stages through silking',
      'Apply a foliar fungicide if lesions are found on susceptible hybrids before or at tasseling',
      'Focus treatment decisions on hybrid susceptibility and disease pressure history',
      'Avoid treating resistant hybrids with low disease pressure',
    ],
    preventionTips: [
      'Plant hybrids with genetic resistance to northern leaf blight',
      'Rotate crops away from corn to reduce residue-borne inoculum',
      'Till to bury and accelerate breakdown of infected residue',
      'Monitor fields with heavy corn residue most closely, especially in cooler, humid regions',
    ],
  ),

  'Corn_(maize)___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Corn',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your corn plant appears healthy with no visible signs of disease or pest damage. Healthy corn leaves are uniformly green and free from lesions, rust pustules, or blighted tissue.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering, particularly during tasseling and grain fill',
      'Fertilise according to soil test recommendations',
      'Scout the lower canopy periodically for early leaf spot symptoms',
      'Maintain proper plant spacing to support healthy growth',
    ],
    preventionTips: [
      'Rotate crops to reduce residue-borne fungal inoculum',
      'Choose hybrids with resistance to common regional diseases',
      'Manage crop residue through tillage where appropriate',
      'Scout fields regularly, especially in warm, humid weather',
    ],
  ),

  'Grape___Black_rot': DiseaseDetail(
    displayName: 'Black Rot',
    plant: 'Grape',
    pathogenType: 'Fungal',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Grape black rot is caused by the fungus Guignardia bidwellii. Round, tan leaf lesions with dark brown-purple margins develop small black fruiting bodies. Infected berries develop light spots that turn the whole berry purple-black, shrivelling into hard "mummies".',
    howItSpreads:
        'The fungus overwinters in mummified berries and infected canes. Spores spread by rain splash to young, expanding leaves and berries, which are most vulnerable in the weeks after bloom. Warm, humid weather accelerates infection.',
    treatmentSteps: [
      'Remove all mummified berries and infected canes during dormant pruning',
      'Apply protectant fungicide beginning before bloom through four weeks after bloom',
      'Rake up and dispose of fallen leaves and mummies',
      'Bury mummies with mulch if removal is not practical',
      'Time sprays to protect berries during their 4–8 week window of highest susceptibility',
    ],
    preventionTips: [
      'Choose a planting site with good air circulation and sun exposure',
      'Remove wild or abandoned grapevines nearby that can harbour the fungus',
      'Prune for an open canopy to speed leaf drying',
      'Practice thorough sanitation each dormant season',
      'Select resistant varieties where suited to your growing region',
    ],
  ),

  'Grape___Esca_(Black_Measles)': DiseaseDetail(
    displayName: 'Esca (Black Measles)',
    plant: 'Grape',
    pathogenType: 'Fungal',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Esca, or black measles, is caused by a complex of wood-infecting fungi. Foliar symptoms show a "tiger-stripe" pattern of interveinal necrosis with yellow or red margins. Berries develop small, dark spots bordered by a purple ring, sometimes affecting the whole berry.',
    howItSpreads:
        'Fungal spores enter through pruning wounds, mainly between late autumn and early spring, and colonise the vascular system of the trunk and cordons. Symptoms often appear years after the original infection and vary with wet spring and hot summer conditions.',
    treatmentSteps: [
      'Prune out and destroy visibly diseased wood where practical',
      'Avoid pruning during wet weather, when spores are most active',
      'Apply wound protectants to large pruning cuts',
      'Retrain affected vines from healthy trunk tissue if the vine is otherwise valuable',
      'Remove and destroy vines with severe apoplexy (sudden shoot collapse)',
    ],
    preventionTips: [
      'Prune during dry weather whenever possible, as this is the best time to limit new infections',
      'Use double pruning or delayed pruning techniques to reduce wound exposure time',
      'Protect large pruning wounds with a wound sealant',
      'Avoid unnecessary large cuts on mature vines',
      'Remove and replace chronically declining vines',
    ],
  ),

  'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)': DiseaseDetail(
    displayName: 'Leaf Blight (Isariopsis Leaf Spot)',
    plant: 'Grape',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Leaf blight, also known as Isariopsis leaf spot, is caused by the fungus Pseudocercospora vitis. It produces large, irregularly shaped spots that are initially dull red to brown, turning black and brittle as they age. It is typically a minor, late-season disease.',
    howItSpreads:
        'The fungus survives on infected leaf debris and spreads via rain splash and humid conditions, similar to other grape leaf spot diseases. It is most common late in the season on vines with inadequate fungicide coverage.',
    treatmentSteps: [
      'Apply a protectant fungicide programme consistent with your broader grape disease spray schedule',
      'Remove and destroy heavily spotted leaves where practical',
      'Improve canopy airflow through leaf removal and shoot thinning',
      'Prioritise coverage later in the season when this disease is most common',
    ],
    preventionTips: [
      'Maintain a consistent fungicide programme throughout the season',
      'Practice canopy management (shoot thinning, leaf removal) to reduce humidity',
      'Remove fallen leaves and debris at the end of the season',
      'Ensure good air circulation and sun exposure at the planting site',
    ],
  ),

  'Grape___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Grape',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your grapevine appears healthy with no visible signs of disease or pest damage. Healthy grape leaves are uniformly green and free from spots, mildew, or discolouration.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering appropriate to your growing region',
      'Fertilise according to soil test results',
      'Prune annually during dormancy for good airflow',
      'Monitor leaves and berries periodically for early disease signs',
    ],
    preventionTips: [
      'Maintain good air circulation through canopy management',
      'Remove mummified berries and infected wood each dormant season',
      'Avoid pruning during wet weather to reduce infection risk',
      'Apply a preventive fungicide programme if black rot or mildew is common locally',
    ],
  ),

  'Peach___Bacterial_spot': DiseaseDetail(
    displayName: 'Bacterial Spot',
    plant: 'Peach',
    pathogenType: 'Bacterial',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Bacterial spot is caused by Xanthomonas arboricola pv. pruni. Leaf lesions begin as angular, grayish, water-soaked spots that become purple and necrotic, often dropping out to leave a "shot-hole" appearance. Fruit develop pitting, cracking, and gumming.',
    howItSpreads:
        'The bacteria overwinter in twig cankers and spread via wind-driven rain and splashing water to leaves and developing fruit. Warm, wet weather with frequent rain favours rapid disease spread.',
    treatmentSteps: [
      'Apply bactericide (e.g. oxytetracycline) from the late dormant period through shuck split',
      'Prune out gummy, blackened branch tips during spring pruning',
      'Avoid working among wet trees, which spreads bacteria',
      'Improve airflow through summer pruning to speed leaf drying',
    ],
    preventionTips: [
      'Plant less-susceptible varieties on exposed orchard edges and more susceptible varieties in sheltered rows',
      'Establish windbreaks to reduce wind-driven rain spread',
      'Avoid excessive nitrogen fertilisation, which increases susceptibility',
      'Prune during dry weather in the dormant season',
      'Use dust-suppressing groundcover near orchards to limit bacterial spread',
    ],
  ),

  'Peach___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Peach',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your peach tree appears healthy with no visible signs of disease or pest damage. Healthy peach leaves are deep green and free from spots, cankers, or shot-hole damage.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering, especially during fruit development',
      'Fertilise according to soil test results',
      'Prune annually to maintain airflow and light penetration',
      'Monitor for early signs of bacterial spot or brown rot',
    ],
    preventionTips: [
      'Maintain good air circulation through regular pruning',
      'Avoid excess nitrogen fertiliser, which increases disease susceptibility',
      'Establish windbreaks in exposed orchard locations',
      'Prune during dry weather to reduce infection risk',
      'Monitor fruit and leaves periodically through the growing season',
    ],
  ),

  'Pepper,_bell___Bacterial_spot': DiseaseDetail(
    displayName: 'Bacterial Spot',
    plant: 'Bell Pepper',
    pathogenType: 'Bacterial',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Bacterial spot in pepper is caused by Xanthomonas species (including X. euvesicatoria). Leaf lesions start as water-soaked spots that become necrotic and angular, with light gray centers and dark margins. Fruit develop raised, dark brown lesions that make them unmarketable.',
    howItSpreads:
        'The bacteria are seed-borne and spread via splashing water, contaminated tools, and worker handling. High temperatures, high humidity, and overhead irrigation strongly favour disease development, especially in greenhouses.',
    treatmentSteps: [
      'Apply copper-based bactericide, ideally combined with mancozeb, at first sign of disease',
      'Remove and destroy heavily infected plants and debris',
      'Avoid overhead irrigation — switch to drip irrigation where possible',
      'Disinfect tools and avoid working among wet plants',
      'Rotate copper sprays with other modes of action to manage resistance',
    ],
    preventionTips: [
      'Use certified pathogen-free seed or treated/disinfected seed',
      'Grow transplants in a clean, disinfected greenhouse environment',
      'Rotate crops and control solanaceous weeds that can harbour the bacteria',
      'Avoid working with plants when they are wet',
      'Choose resistant varieties where available',
    ],
  ),

  'Pepper,_bell___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Bell Pepper',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your bell pepper plant appears healthy with no visible signs of disease or pest damage. Healthy pepper leaves are deep green and free from spots, wilting, or discolouration.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering — peppers prefer consistent, moderate moisture',
      'Fertilise with a balanced fertiliser through the growing season',
      'Stake or cage plants for support as fruit develops',
      'Monitor leaves weekly for early signs of bacterial spot',
    ],
    preventionTips: [
      'Water at the base to keep foliage dry',
      'Use certified disease-free seed or transplants',
      'Rotate crops each season and control solanaceous weeds',
      'Avoid working in the garden when plants are wet',
      'Inspect for pests such as aphids and thrips weekly',
    ],
  ),

  'Potato___Early_blight': DiseaseDetail(
    displayName: 'Early Blight',
    plant: 'Potato',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Early blight in potato is caused by the fungus Alternaria solani. Affected leaves develop circular to angular dark brown lesions with concentric rings forming a target-board pattern, usually on the oldest leaves first. Infected tubers show a brown, corky dry rot.',
    howItSpreads:
        'The fungus overwinters on potato debris, in soil, and on tubers. Spores spread by wind and splashing water when warm, wet conditions from dew, rain, or irrigation provide sufficient leaf moisture for infection, particularly on stressed or senescing plants.',
    treatmentSteps: [
      'Apply a protectant fungicide (mancozeb or chlorothalonil) once symptoms appear',
      'Maintain good soil fertility — stressed plants are more susceptible',
      'Remove severely infected foliage where practical',
      'Avoid overhead irrigation late in the day',
      'Harvest promptly once vines have died down to limit tuber infection',
    ],
    preventionTips: [
      'Rotate to a non-solanaceous crop for at least three years',
      'Control volunteer potatoes and solanaceous weeds that harbour the fungus',
      'Plant certified disease-free seed potatoes',
      'Maintain balanced soil fertility to reduce plant stress',
      'Avoid prolonged leaf wetness through proper irrigation timing',
    ],
  ),

  'Potato___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Potato',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your potato plant appears healthy with no visible signs of disease or pest damage. Healthy potato leaves are deep green and free from lesions, wilting, or discolouration.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular, even watering — inconsistent moisture affects tuber quality',
      'Fertilise according to soil test recommendations',
      'Hill soil around stems as plants grow to protect developing tubers',
      'Monitor leaves weekly for early blight or late blight symptoms',
    ],
    preventionTips: [
      'Plant certified disease-free seed potatoes',
      'Rotate crops — avoid planting potatoes in the same spot for 3–4 years',
      'Avoid overhead irrigation late in the day',
      'Remove volunteer potato plants and solanaceous weeds nearby',
      'Harvest and cure tubers properly to reduce storage rot',
    ],
  ),

  'Raspberry___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Raspberry',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your raspberry plant appears healthy with no visible signs of disease or pest damage. Healthy raspberry leaves are green and free from spots, rust, or cane discolouration.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering — raspberries need consistent moisture, especially during fruiting',
      'Fertilise annually based on soil test results',
      'Prune out old canes after fruiting to maintain airflow',
      'Monitor canes and leaves periodically for early signs of cane blight or rust',
    ],
    preventionTips: [
      'Maintain good air circulation through proper cane spacing and pruning',
      'Water at the base to keep foliage dry',
      'Remove and destroy old fruiting canes after harvest',
      'Avoid planting in poorly drained soil',
      'Inspect new canes for signs of disease before planting',
    ],
  ),

  'Soybean___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Soybean',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your soybean plant appears healthy with no visible signs of disease or pest damage. Healthy soybean leaves are uniformly green and free from spots, rust pustules, or wilting.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering appropriate to the growth stage',
      'Fertilise and manage soil fertility based on soil test results',
      'Scout fields periodically for early leaf spot or rust symptoms',
      'Maintain proper plant spacing for airflow',
    ],
    preventionTips: [
      'Rotate crops to reduce residue-borne fungal inoculum',
      'Choose varieties with resistance to common regional diseases',
      'Scout fields regularly, especially during warm, humid weather',
      'Manage field drainage to avoid prolonged leaf wetness',
    ],
  ),

  'Squash___Powdery_mildew': DiseaseDetail(
    displayName: 'Powdery Mildew',
    plant: 'Squash',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Powdery mildew in squash is caused mainly by the fungus Podosphaera xanthii. White, powdery fungal growth develops on leaves, stems, and petioles, usually starting on older or shaded leaves. Severely affected leaves senesce early, reducing fruit yield and quality.',
    howItSpreads:
        'The fungus produces abundant airborne spores that spread readily by wind. Infection is favoured by humid conditions with temperatures around 20–27°C; drier conditions promote colony growth and further spore production once established.',
    treatmentSteps: [
      'Apply a fungicide labelled for powdery mildew at first sign of white patches',
      'Remove and destroy heavily infected leaves',
      'Improve air circulation by spacing plants and thinning dense foliage',
      'Alternate fungicide modes of action to reduce resistance risk',
    ],
    preventionTips: [
      'Choose resistant squash varieties where available',
      'Space plants adequately to promote airflow',
      'Avoid excessive nitrogen fertilisation, which encourages susceptible new growth',
      'Water at the base rather than overhead',
      'Monitor older, shaded leaves closely — they are usually the first affected',
    ],
  ),

  'Strawberry___Leaf_scorch': DiseaseDetail(
    displayName: 'Leaf Scorch',
    plant: 'Strawberry',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Leaf scorch is caused by the fungus Diplocarpon earlianum. It produces numerous small, irregular purple-to-brown lesions with indistinct borders on the upper leaf surface. In heavy infections, leaves take on a burnt or scorched appearance, dry up, and curl at the margins.',
    howItSpreads:
        'The fungus overwinters in infected leaf debris and produces spores in wet spring conditions, spread by splashing water and wind. Long periods of leaf wetness (12 hours or more) at moderate temperatures (15–25°C) favour disease development.',
    treatmentSteps: [
      'Apply a labelled fungicide (e.g. thiophanate-methyl) beginning at bloom if disease is present',
      'Remove and destroy heavily infected leaves',
      'Improve airflow through proper plant spacing',
      'Switch to drip irrigation where possible to reduce leaf wetness',
      'Repeat fungicide applications at 2-week intervals if wet conditions persist',
    ],
    preventionTips: [
      'Remove old and infected foliage at the end of the season',
      'Use drip or furrow irrigation instead of overhead watering',
      'Irrigate in the morning so foliage dries quickly',
      'Choose resistant or tolerant strawberry varieties',
      'Renew plantings frequently, as disease is usually less severe in the first two years',
    ],
  ),

  'Strawberry___healthy': DiseaseDetail(
    displayName: 'Healthy',
    plant: 'Strawberry',
    pathogenType: 'None',
    severity: 'None',
    isHealthy: true,
    description:
        'Your strawberry plant appears healthy with no visible signs of disease or pest damage. Healthy strawberry leaves are bright green and free from spots, scorching, or powdery growth.',
    howItSpreads: 'No disease detected.',
    treatmentSteps: [
      'Continue regular watering, preferably with drip irrigation',
      'Fertilise according to soil test recommendations',
      'Remove old or damaged leaves periodically',
      'Monitor leaves weekly for early signs of leaf spot or leaf scorch',
    ],
    preventionTips: [
      'Water at the base to keep foliage dry',
      'Maintain good air circulation through proper plant spacing',
      'Remove plant debris at the end of the season',
      'Renew plantings every few years to reduce disease build-up',
      'Choose resistant varieties where available',
    ],
  ),

  'Tomato___Septoria_leaf_spot': DiseaseDetail(
    displayName: 'Septoria Leaf Spot',
    plant: 'Tomato',
    pathogenType: 'Fungal',
    severity: 'Moderate',
    isHealthy: false,
    description:
        'Septoria leaf spot is caused by the fungus Septoria lycopersici. It produces small, circular lesions with dark brown margins and tan-to-gray centers, often with tiny black fruiting bodies visible in the centre. Lesions typically start on the lower, older leaves.',
    howItSpreads:
        'The fungus survives on infected plant debris left in or on the soil, and on some solanaceous weeds. Spores spread by wind and splashing rain during moderate, wet weather, first infecting lower leaves before progressing up the plant.',
    treatmentSteps: [
      'Remove and destroy infected lower leaves, but avoid removing too many at once',
      'Apply a fungicide containing chlorothalonil, copper, or mancozeb before disease becomes established',
      'Water at the base and avoid overhead irrigation',
      'Mulch to reduce soil splash onto lower leaves',
      'Prune the lowest leaf branches once plants are established and fruiting',
    ],
    preventionTips: [
      'Rotate crops with a non-host for at least one season',
      'Remove all crop debris and control solanaceous weeds after harvest',
      'Use raised beds and rotate which bed hosts tomatoes each year',
      'Avoid overhead irrigation and night watering',
      'Space plants for good air circulation',
    ],
  ),

  'Tomato___Target_Spot': DiseaseDetail(
    displayName: 'Target Spot',
    plant: 'Tomato',
    pathogenType: 'Fungal',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Target spot is caused by the fungus Corynespora cassiicola. Leaf lesions appear as small necrotic spots with light brown centers and dark margins, often starting deep within the canopy. Fruit develop small brown, sunken flecks that expand into deeply pitted lesions.',
    howItSpreads:
        'The fungus spreads through wind-blown and splashing spores, favoured by moderate temperatures (21–27°C) and prolonged leaf wetness. Damage from wind-blown sand or debris can predispose fruit to infection.',
    treatmentSteps: [
      'Apply fungicides effective against target spot, such as chlorothalonil or azoxystrobin, at first sign of disease',
      'Remove and destroy heavily infected leaves and fruit',
      'Improve airflow through pruning and proper plant spacing',
      'Rotate fungicide modes of action to manage resistance',
      'Monitor deep within the canopy, where symptoms often begin',
    ],
    preventionTips: [
      'Rotate crops away from tomato and other susceptible hosts',
      'Remove and destroy crop debris after harvest',
      'Avoid overhead irrigation and prolonged leaf wetness',
      'Space plants adequately for good air circulation',
      'Scout the lower and inner canopy regularly, especially in warm, humid weather',
    ],
  ),

  'Tomato___Tomato_mosaic_virus': DiseaseDetail(
    displayName: 'Tomato Mosaic Virus',
    plant: 'Tomato',
    pathogenType: 'Viral',
    severity: 'Severe',
    isHealthy: false,
    description:
        'Tomato mosaic virus (ToMV) causes mottled light and dark green patterns on leaves, leaf curling or malformation, stunted growth, and uneven fruit ripening. There is no cure once a plant is infected — the virus can persist in plant debris and soil for up to two years.',
    howItSpreads:
        'ToMV spreads mechanically through contaminated seed, hands, tools, and clothing during routine tasks like tying, pruning, and harvesting. It can also survive in plant debris and on stakes or trellises for extended periods, and enters plants through minor wounds.',
    treatmentSteps: [
      'Remove and destroy infected plants promptly to reduce spread',
      'Wash hands and disinfect tools between handling different plants',
      'Avoid handling plants after using tobacco products, a known virus source',
      'Do not save seed from infected plants',
      'Consult local extension services for lab confirmation if unsure of diagnosis',
    ],
    preventionTips: [
      'Use certified virus-free or hot-water/bleach-treated seed',
      'Choose resistant varieties, marked with ToMV or TMV resistance codes',
      'Disinfect stakes, trellises, and tools between growing seasons',
      'Wash hands thoroughly before handling plants, especially after smoking',
      'Remove and destroy infected plant debris and weeds promptly',
    ],
  ),
};

// ── Helper to get detail with fallback ────────────────────────

DiseaseDetail getDetail(String label, {
  required String displayName,
  required String plant,
  required String pathogenType,
  required String severity,
  required bool isHealthy,
  // Kept as an optional param for backward compatibility with existing
  // call sites (e.g. wherever getDetail() is invoked after inference).
  // It is no longer used to populate DiseaseDetail — actual
  // recommendations are now fetched live by HybridRecommendationEngine
  // from the recommendation_pool table. Safe to remove this parameter
  // entirely from callers once they're updated.
  List<Map<String, dynamic>> recommendations = const [],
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
    treatmentSteps: recommendations.isNotEmpty
        ? recommendations.map((r) => r['treatment'] as String).toList()
        : [
            'Consult a local agricultural extension officer for a tailored treatment plan',
            'Isolate the affected plant to prevent potential spread',
            'Monitor closely over the next few days for symptom changes',
          ],
    preventionTips: [
      'Inspect plants regularly for early symptoms',
      'Maintain good air circulation by proper spacing',
      'Water at the base to keep foliage dry',
      'Remove and destroy infected plant material promptly',
      'Rotate crops each season',
    ],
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

  // Live hybrid recommendations (50% KB / 30% CB / 20% PB), fetched once
  // when the screen loads. Replaces the old hardcoded per-pathogen lists.
  late final Future<List<Map<String, dynamic>>> _recommendationsFuture;

  DiseaseDetail get d => widget.detail;
  bool get isHealthy => d.isHealthy;
  Color get statusColor => isHealthy ? AppColors.teal : AppColors.red;

  @override
  void initState() {
    super.initState();
    _recommendationsFuture = HybridRecommendationEngine.generateRecommendations(
      plant: d.plant,
      pathogenType: d.pathogenType,
      severity: d.severity,
      disease: widget.label,
    );
  }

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

        // Recommendations — generated live by HybridRecommendationEngine
        // from the recommendation_pool table (KB 50% / CB 30% / PB 20%).
        _SectionCard(
          icon: Icons.recommend_outlined,
          iconColor: AppColors.primary,
          title:
              'Personalised recommendations\n· Multi-model fusion: 50% knowledge · 30% content · 20% popularity',
          titleSize: 13,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _recommendationsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return const Text(
                  'Could not load personalised recommendations. Please try again.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMid,
                  ),
                );
              }

              final recs = snapshot.data!;

              return Column(
                children: recs.asMap().entries.map((e) {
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
              );
            },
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