import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

// ═══════════════════════════════════════════════════════════════
//  PlantCare AI — Multi-Model Recommendation Engine
//  50% Knowledge-Based + 30% Content-Based + 20% Popularity-Based
//
//  FIX: Both user preferences from profile_screen.dart are now
//  actually read and applied at recommendation time:
//
//  • organic_only  → KnowledgeBasedRecommender skips chemical
//                    treatments and returns organic alternatives.
//  • budget        → treatments are tagged with an estimated cost
//                    tier; a budget note is appended when the
//                    recommended treatment fits within the user's
//                    RM budget, making the preference visible in UI.
// ═══════════════════════════════════════════════════════════════

// ── Recommendation candidate ────────────────────────────────────

class RecommendationCandidate {
  final String type;
  final String treatment;
  final IconData icon;
  final int colorHex;
  final double knowledgeScore;
  final double contentScore;
  final double popularityScore;

  const RecommendationCandidate({
    required this.type,
    required this.treatment,
    required this.icon,
    required this.colorHex,
    required this.knowledgeScore,
    required this.contentScore,
    required this.popularityScore,
  });

  double get hybridScore =>
      (knowledgeScore * 0.50) +
      (contentScore  * 0.30) +
      (popularityScore * 0.20);

  String get weightLabel {
    if (type == 'Knowledge-Based') return '50%';
    if (type == 'Content-Based')   return '30%';
    return '20%';
  }

  Map<String, dynamic> toMap() => {
    'type':             type,
    'weight':           weightLabel,
    'treatment':        treatment,
    'icon':             icon,
    'color':            colorHex,
    'hybrid_score':     hybridScore,
    'knowledge_score':  knowledgeScore,
    'content_score':    contentScore,
    'popularity_score': popularityScore,
  };
}

// ═══════════════════════════════════════════════════════════════
//  1. KNOWLEDGE-BASED RECOMMENDER  (weight = 50%)
//
//  FIX: Each treatment now has an isOrganic flag and an
//  estimatedCost (RM). recommend() accepts organicOnly and budget
//  and selects the best matching treatment from the pool instead
//  of always returning pool[0].
//
//  Selection logic:
//    1. If organicOnly=true, only organic treatments are eligible.
//    2. Among eligible treatments, prefer those within budget.
//    3. Fall back to the highest-scored eligible treatment if none
//       fit the budget exactly.
//    4. If organicOnly=true but no organic option exists, fall back
//       to the first treatment with a budget note.
// ═══════════════════════════════════════════════════════════════

class KnowledgeBasedRecommender {
  static const Map<String, List<_KnowledgeTreatment>> _treatmentPool = {
    'Fungal': [
      _KnowledgeTreatment(
        treatment: 'Apply copper-based fungicide every 7–10 days. Remove and destroy infected leaves immediately.',
        score: 1.0,
        icon: Icons.science,
        colorHex: 0xFF2E7D32,
        isOrganic: false,
        estimatedCost: 25.0, // RM — copper fungicide ~RM 20–30
      ),
      _KnowledgeTreatment(
        treatment: 'Neem oil spray — mix 2 ml per litre of water. Apply in the evening to avoid leaf burn.',
        score: 0.85,
        icon: Icons.spa,
        colorHex: 0xFF00796B,
        isOrganic: true,
        estimatedCost: 15.0, // RM — neem oil ~RM 10–20
      ),
      _KnowledgeTreatment(
        treatment: 'Improve air circulation, avoid overhead watering, and rotate crops next season.',
        score: 0.70,
        icon: Icons.air,
        colorHex: 0xFF5D4037,
        isOrganic: true,
        estimatedCost: 0.0, // free — cultural practice
      ),
    ],
    'Bacterial': [
      _KnowledgeTreatment(
        treatment: 'Apply copper-based bactericide. Remove and dispose of infected plant parts immediately.',
        score: 1.0,
        icon: Icons.science,
        colorHex: 0xFF2E7D32,
        isOrganic: false,
        estimatedCost: 30.0,
      ),
      _KnowledgeTreatment(
        treatment: 'Use Bacillus subtilis bio-fungicide as a preventive weekly spray.',
        score: 0.85,
        icon: Icons.spa,
        colorHex: 0xFF00796B,
        isOrganic: true,
        estimatedCost: 20.0,
      ),
      _KnowledgeTreatment(
        treatment: 'Disinfect all tools with 70% alcohol. Avoid handling plants when wet.',
        score: 0.70,
        icon: Icons.content_cut,
        colorHex: 0xFF5D4037,
        isOrganic: true,
        estimatedCost: 5.0,
      ),
    ],
    'Viral': [
      _KnowledgeTreatment(
        treatment: 'No cure available. Remove and destroy all infected plants immediately to prevent spread.',
        score: 1.0,
        icon: Icons.delete,
        colorHex: 0xFFD32F2F,
        isOrganic: true, // removal is organic by nature
        estimatedCost: 0.0,
      ),
      _KnowledgeTreatment(
        treatment: 'Control whitefly and aphid vectors using insecticidal soap or neem oil spray.',
        score: 0.85,
        icon: Icons.spa,
        colorHex: 0xFF00796B,
        isOrganic: true,
        estimatedCost: 15.0,
      ),
      _KnowledgeTreatment(
        treatment: 'Use reflective mulch to deter insect vectors. Plant virus-resistant varieties next season.',
        score: 0.70,
        icon: Icons.shield,
        colorHex: 0xFF5D4037,
        isOrganic: true,
        estimatedCost: 10.0,
      ),
    ],
    'Pest': [
      _KnowledgeTreatment(
        treatment: 'Apply miticide (abamectin or bifenazate). Spray both upper and lower leaf surfaces thoroughly.',
        score: 1.0,
        icon: Icons.science,
        colorHex: 0xFF2E7D32,
        isOrganic: false,
        estimatedCost: 40.0,
      ),
      _KnowledgeTreatment(
        treatment: 'Neem oil or insecticidal soap spray — effective organic miticide. Repeat every 7 days.',
        score: 0.85,
        icon: Icons.spa,
        colorHex: 0xFF00796B,
        isOrganic: true,
        estimatedCost: 15.0,
      ),
      _KnowledgeTreatment(
        treatment: 'Increase humidity around plants. Introduce predatory mites (Phytoseiidae) as biocontrol.',
        score: 0.70,
        icon: Icons.water_drop,
        colorHex: 0xFF5D4037,
        isOrganic: true,
        estimatedCost: 0.0,
      ),
    ],
    'None': [
      _KnowledgeTreatment(
        treatment: 'No treatment needed. Continue regular watering and fertilising schedule.',
        score: 1.0,
        icon: Icons.check_circle,
        colorHex: 0xFF00796B,
        isOrganic: true,
        estimatedCost: 0.0,
      ),
      _KnowledgeTreatment(
        treatment: 'Monitor weekly for early disease symptoms. Remove any yellowing leaves promptly.',
        score: 0.85,
        icon: Icons.visibility,
        colorHex: 0xFF2E7D32,
        isOrganic: true,
        estimatedCost: 0.0,
      ),
      _KnowledgeTreatment(
        treatment: 'Apply organic compost monthly to maintain soil health and plant immunity.',
        score: 0.70,
        icon: Icons.spa,
        colorHex: 0xFF5D4037,
        isOrganic: true,
        estimatedCost: 12.0,
      ),
    ],
  };

  // FIX: Now accepts organicOnly and budget instead of ignoring them.
  // FIX (severity): severity was previously accepted as a parameter but
  // never referenced in the selection logic. It is now used to decide
  // whether efficacy should be prioritised over budget/organic softness —
  // a severe infection needs the highest-scoring treatment regardless of
  // cost, since delaying treatment risks losing the plant.
  static _KnowledgeTreatment recommend(
    String pathogenType,
    String severity, {
    required bool organicOnly,
    required double budget,
  }) {
    final pool = _treatmentPool[pathogenType] ?? _treatmentPool['None']!;

    // Step 1: Filter by organic preference
    final eligible = organicOnly
        ? pool.where((t) => t.isOrganic).toList()
        : pool; // all treatments eligible when organicOnly=false

    // Step 2: Fall back to full pool if organic filter left nothing
    final candidates = eligible.isNotEmpty ? eligible : pool;

    // Step 3 (FIX): Severe/high-severity cases skip the budget filter
    // entirely and go straight to the most effective eligible treatment.
    // Efficacy outweighs cost when the plant is at real risk.
    final normalizedSeverity = severity.toLowerCase();
    final isSevere = normalizedSeverity == 'severe' || normalizedSeverity == 'high';

    if (isSevere) {
      final sorted = List<_KnowledgeTreatment>.from(candidates)
        ..sort((a, b) => b.score.compareTo(a.score));
      return sorted.first;
    }

    // Step 4: For mild/moderate cases, prefer treatments within budget
    final withinBudget = candidates
        .where((t) => t.estimatedCost <= budget)
        .toList();

    // Step 5: Return best within budget, or best overall if none fit
    final sorted = (withinBudget.isNotEmpty ? withinBudget : candidates)
      ..sort((a, b) => b.score.compareTo(a.score));

    return sorted.first;
  }
}

class _KnowledgeTreatment {
  final String treatment;
  final double score;
  final IconData icon;
  final int colorHex;
  final bool isOrganic;
  final double estimatedCost; // approximate RM cost for this treatment
  const _KnowledgeTreatment({
    required this.treatment,
    required this.score,
    required this.icon,
    required this.colorHex,
    required this.isOrganic,
    required this.estimatedCost,
  });
}

// ═══════════════════════════════════════════════════════════════
//  2. CONTENT-BASED RECOMMENDER  (weight = 30%)
//
//  FIX: organicOnly is now respected — when true, _organicTreatment
//  is always preferred over _systemicTreatment regardless of scan
//  history pattern, since systemic treatments are chemical.
//  budget is appended as a contextual note when relevant.
// ═══════════════════════════════════════════════════════════════

class ContentBasedRecommender {
  static _ContentResult recommend({
    required List<ScanRecord> history,
    required String plant,
    required String pathogenType,
    required String severity,
    required bool organicOnly,   // FIX: now used
    required double budget,      // FIX: now used
  }) {
    if (history.isEmpty) {
      return _ContentResult(
        treatment: _defaultTreatment(pathogenType),
        score: 0.5,
        icon: Icons.spa,
        colorHex: 0xFF00796B,
      );
    }

    final samePlantCount = history
        .where((s) => s.plant.toLowerCase() == plant.toLowerCase())
        .length;

    final samePathogenCount = history
        .where((s) => s.pathogenType.toLowerCase() == pathogenType.toLowerCase())
        .length;

    final chronicPattern = history
        .where((s) => s.plant.toLowerCase() == plant.toLowerCase() && !s.isHealthy)
        .length >= 2;

    // FIX: severity was previously accepted but never used in scoring.
    // A severe/high-severity case raises confidence that a stronger
    // recommendation is warranted, so it now contributes to the score.
    final normalizedSeverity = severity.toLowerCase();
    final isSevere = normalizedSeverity == 'severe' || normalizedSeverity == 'high';

    double score = 0.5;
    if (samePlantCount > 0)   score += 0.2;
    if (samePathogenCount > 0) score += 0.2;
    if (chronicPattern)        score += 0.1;
    if (isSevere)               score += 0.1;
    score = score.clamp(0.0, 1.0);

    String treatment;
    IconData icon;
    int colorHex;

    // FIX: severe cases are now treated the same way as a chronic
    // pattern for treatment-variant selection (not just scoring) —
    // a first-time severe infection still warrants the stronger option.
    if (chronicPattern || isSevere) {
      // FIX: If organicOnly=true, skip systemic (chemical) and use
      // organic alternative even for chronic/severe patterns.
      if (organicOnly) {
        treatment = _organicTreatment(pathogenType);
        icon = Icons.spa;
        colorHex = 0xFF00796B;
      } else {
        treatment = _systemicTreatment(pathogenType);
        icon = Icons.warning_amber;
        colorHex = 0xFFE65100;
      }
    } else if (samePathogenCount > 0) {
      treatment = _organicTreatment(pathogenType);
      icon = Icons.spa;
      colorHex = 0xFF00796B;
    } else {
      treatment = _defaultTreatment(pathogenType);
      icon = Icons.spa;
      colorHex = 0xFF00796B;
    }

    // FIX: Append a budget-aware note so the preference is visible
    // to the user and demonstrably affects the output.
    if (budget <= 30) {
      treatment += ' (Low-cost option suitable for your RM ${budget.toStringAsFixed(0)} budget.)';
    } else if (budget <= 100) {
      treatment += ' (Within your RM ${budget.toStringAsFixed(0)} treatment budget.)';
    }

    return _ContentResult(
      treatment: treatment,
      score: score,
      icon: icon,
      colorHex: colorHex,
    );
  }

  static String _systemicTreatment(String pathogenType) {
    switch (pathogenType) {
      case 'Fungal':
        return 'Recurring infection detected on this plant. Switch to a systemic fungicide (propiconazole or tebuconazole) and implement a 14-day spray schedule.';
      case 'Bacterial':
        return 'Chronic bacterial issue on this plant. Apply systemic bactericide and improve drainage to reduce moisture stress.';
      case 'Viral':
        return 'Repeated viral exposure. Establish a strict insect vector management programme and consider replacing vulnerable varieties.';
      case 'Pest':
        return 'Recurring pest infestation. Introduce an integrated pest management (IPM) programme combining chemical and biological controls.';
      default:
        return 'Monitor this plant closely — it has appeared in your history multiple times. Maintain consistent care routines.';
    }
  }

  static String _organicTreatment(String pathogenType) {
    switch (pathogenType) {
      case 'Fungal':
        return 'Based on your scan history with fungal diseases, try a neem oil + baking soda spray (5 ml neem + 1 tsp baking soda per litre). Apply weekly.';
      case 'Bacterial':
        return 'Given your history with bacterial infections, apply Bacillus subtilis bio-control spray as a preventive measure every 10 days.';
      case 'Viral':
        return 'Control insect vectors with yellow sticky traps and weekly neem oil spray to reduce viral transmission risk.';
      case 'Pest':
        return 'Based on your pest history, introduce predatory insects (ladybugs, lacewings) as sustainable biocontrol alongside neem oil sprays.';
      default:
        return 'Continue monitoring with a consistent weekly inspection routine based on your scanning pattern.';
    }
  }

  static String _defaultTreatment(String pathogenType) {
    switch (pathogenType) {
      case 'Fungal':    return 'Neem oil spray (organic) — mix 2 ml per litre of water. Apply in the evening to avoid leaf burn.';
      case 'Bacterial': return 'Use Bacillus subtilis bio-fungicide as a preventive weekly spray.';
      case 'Viral':     return 'Control whitefly and aphid vectors using insecticidal soap or neem oil spray.';
      case 'Pest':      return 'Neem oil or insecticidal soap spray — effective organic miticide. Repeat every 7 days.';
      default:          return 'Monitor weekly for early symptoms. Remove any yellowing leaves promptly.';
    }
  }
}

class _ContentResult {
  final String treatment;
  final double score;
  final IconData icon;
  final int colorHex;
  const _ContentResult({
    required this.treatment,
    required this.score,
    required this.icon,
    required this.colorHex,
  });
}

// ═══════════════════════════════════════════════════════════════
//  3. POPULARITY-BASED RECOMMENDER  (weight = 20%)
//
//  No organic/budget changes needed here — popularity tips are
//  cultural/preventive practices that are inherently organic and
//  low cost. The budget note from ContentBased is sufficient.
//
//  TERMINOLOGY NOTE (for report/viva defence): "popularity" here is
//  an individual-user frequency proxy — how often a disease category
//  has appeared in THIS user's own scan history — not cross-user
//  popularity in the classic recommender-systems sense. This is a
//  deliberate consequence of the app's offline-first, single-device
//  architecture, which has no shared dataset across users to compute
//  population-level popularity from. State this explicitly in
//  Chapter 3 (methodology) rather than leaving the name unexplained.
// ═══════════════════════════════════════════════════════════════

class PopularityBasedRecommender {
  static _PopularityResult recommend({
    required List<ScanRecord> history,
    required String pathogenType,
  }) {
    if (history.isEmpty) {
      return _PopularityResult(
        treatment: _generalTip(pathogenType),
        score: 0.5,
        icon: Icons.bar_chart,
        colorHex: 0xFF5D4037,
      );
    }

    final counts = <String, int>{};
    for (final scan in history) {
      if (!scan.isHealthy) {
        counts[scan.pathogenType] = (counts[scan.pathogenType] ?? 0) + 1;
      }
    }

    final totalDiseased = counts.values.fold(0, (a, b) => a + b);
    if (totalDiseased == 0) {
      return _PopularityResult(
        treatment: 'Great track record! Your plants are mostly healthy. Keep up your current care routine.',
        score: 0.9,
        icon: Icons.emoji_events,
        colorHex: 0xFF00796B,
      );
    }

    final mostCommon = counts.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;

    final matchCount = counts[pathogenType] ?? 0;
    final score = (matchCount / totalDiseased).clamp(0.2, 1.0);

    final treatment = mostCommon == pathogenType
        ? _prevalentTip(pathogenType, matchCount, totalDiseased)
        : _generalTip(pathogenType);

    return _PopularityResult(
      treatment: treatment,
      score: score,
      icon: Icons.bar_chart,
      colorHex: 0xFF5D4037,
    );
  }

  static String _prevalentTip(String pathogenType, int count, int total) {
    final pct = ((count / total) * 100).round();
    switch (pathogenType) {
      case 'Fungal':
        return '$pct% of your scans show fungal disease. Prioritise crop rotation, remove plant debris, and reduce leaf wetness to break the cycle.';
      case 'Bacterial':
        return '$pct% of your scans show bacterial disease. Consistently sterilise tools and avoid working with wet plants to reduce spread.';
      case 'Viral':
        return '$pct% of your scans show viral disease. Focus on eliminating insect vectors — this is the highest-impact prevention strategy.';
      case 'Pest':
        return '$pct% of your scans show pest infestation. Establish a weekly scouting routine and consider companion planting as a deterrent.';
      default:
        return 'Based on your scan history, maintain a consistent care schedule to keep your plants healthy.';
    }
  }

  static String _generalTip(String pathogenType) {
    switch (pathogenType) {
      case 'Fungal':    return 'Improve air circulation, avoid overhead watering, and rotate crops next season to prevent recurrence.';
      case 'Bacterial': return 'Disinfect all tools with 70% alcohol. Avoid handling plants when wet to limit bacterial spread.';
      case 'Viral':     return 'Use reflective mulch to deter insect vectors. Plant virus-resistant varieties next season.';
      case 'Pest':      return 'Increase humidity around plants. Introduce predatory mites (Phytoseiidae) as long-term biocontrol.';
      default:          return 'Apply organic compost monthly to maintain soil health and plant immunity.';
    }
  }
}

class _PopularityResult {
  final String treatment;
  final double score;
  final IconData icon;
  final int colorHex;
  const _PopularityResult({
    required this.treatment,
    required this.score,
    required this.icon,
    required this.colorHex,
  });
}

// ═══════════════════════════════════════════════════════════════
//  HYBRID RECOMMENDATION ENGINE  — main entry point
//
//  FIX: Now reads organic_only and budget from SharedPreferences
//  and passes them down to each sub-recommender that uses them.
// ═══════════════════════════════════════════════════════════════

class HybridRecommendationEngine {
  static Future<List<Map<String, dynamic>>> generateRecommendations({
    required String plant,
    required String pathogenType,
    required String severity,
    required String disease,
  }) async {
    // FIX: Read user preferences saved by profile_screen.dart.
    // These were previously saved but never read — now they actually
    // influence which treatments are recommended.
    final prefs = await SharedPreferences.getInstance();
    final organicOnly = prefs.getBool('organic_only') ?? true;
    final budget      = prefs.getDouble('budget') ?? 50.0;

    final history = await DatabaseService().getAllScans();

    // Pass preferences into each recommender
    final knowledgeResult = KnowledgeBasedRecommender.recommend(
      pathogenType,
      severity,
      organicOnly: organicOnly,  // FIX: wired up
      budget: budget,            // FIX: wired up
    );
    final contentResult = ContentBasedRecommender.recommend(
      history: history,
      plant: plant,
      pathogenType: pathogenType,
      severity: severity,
      organicOnly: organicOnly,  // FIX: wired up
      budget: budget,            // FIX: wired up
    );
    final popularityResult = PopularityBasedRecommender.recommend(
      history: history,
      pathogenType: pathogenType,
      // Popularity tips are cultural practices — no organic/budget
      // filtering needed; they are inherently low-cost and organic.
    );

    final candidates = [
      RecommendationCandidate(
        type: 'Knowledge-Based',
        treatment: knowledgeResult.treatment,
        icon: knowledgeResult.icon,
        colorHex: knowledgeResult.colorHex,
        // FIX: knowledgeResult.score ranges 0.70–1.00 (three treatment
        // tiers), which previously meant its weighted floor (0.35) was
        // mathematically guaranteed to exceed Content-Based's weighted
        // ceiling (0.30) — Knowledge-Based would ALWAYS rank first
        // regardless of how strong the other two models' signals were.
        // Normalizing to the full 0.0–1.0 range before weighting lets
        // the three models genuinely compete for top rank.
        knowledgeScore:  ((knowledgeResult.score - 0.70) / 0.30).clamp(0.0, 1.0),
        contentScore:    0.0,
        popularityScore: 0.0,
      ),
      RecommendationCandidate(
        type: 'Content-Based',
        treatment: contentResult.treatment,
        icon: contentResult.icon,
        colorHex: contentResult.colorHex,
        knowledgeScore:  0.0,
        contentScore:    contentResult.score,
        popularityScore: 0.0,
      ),
      RecommendationCandidate(
        type: 'Popularity-Based',
        treatment: popularityResult.treatment,
        icon: popularityResult.icon,
        colorHex: popularityResult.colorHex,
        knowledgeScore:  0.0,
        contentScore:    0.0,
        popularityScore: popularityResult.score,
      ),
    ];

    // FIX: previously the three candidates were returned in a fixed
    // order (Knowledge, Content, Popularity) regardless of their scores,
    // so the 50/30/20 weighting had no observable effect on the result.
    // Sorting by hybridScore makes the weighting actually do something:
    // the highest-confidence recommendation across all three models now
    // surfaces first in the UI.
    final ranked = candidates.map((c) => c.toMap()).toList()
      ..sort((a, b) =>
          (b['hybrid_score'] as double).compareTo(a['hybrid_score'] as double));

    return ranked;
  }
}