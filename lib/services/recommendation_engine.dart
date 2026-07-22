import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

// ═══════════════════════════════════════════════════════════════
//  PlantCare AI — Multi-Model Recommendation Engine
//  50% Knowledge-Based + 30% Content-Based + 20% Popularity-Based
//
//  REFACTOR NOTE (Chapter 3 / viva relevance): All treatment text
//  previously lived as literal Dart strings inside this file
//  (_treatmentPool map, switch-case functions). That content has
//  been moved 1:1, unchanged, into the `recommendation_pool` sqflite
//  table, seeded from assets/data/recommendation_pool.csv. This file
//  now contains ZERO treatment text literals — only the selection
//  logic (organic/budget/severity/history rules) and the 50/30/20
//  weighting, which are the actual intellectual content of the
//  hybrid design. Query DatabaseService().getPoolRows()/getPoolRow()
//  for how the data is retrieved.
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
      (contentScore * 0.30) +
      (popularityScore * 0.20);

  String get weightLabel {
    if (type == 'Knowledge-Based') return '50%';
    if (type == 'Content-Based') return '30%';
    return '20%';
  }

  Map<String, dynamic> toMap() => {
        'type': type,
        'weight': weightLabel,
        'treatment': treatment,
        'icon': icon,
        'color': colorHex,
        'hybrid_score': hybridScore,
        'knowledge_score': knowledgeScore,
        'content_score': contentScore,
        'popularity_score': popularityScore,
      };
}

// ── Shared icon/color lookup ─────────────────────────────────────
// Maps the icon_name / color_hex strings stored in the DB back to
// real Flutter IconData/int values. This mapping is UI plumbing,
// not treatment content, so it staying in Dart source is fine.

IconData _iconFromName(String name) {
  const map = <String, IconData>{
    'science': Icons.science,
    'spa': Icons.spa,
    'air': Icons.air,
    'content_cut': Icons.content_cut,
    'delete': Icons.delete,
    'shield': Icons.shield,
    'water_drop': Icons.water_drop,
    'check_circle': Icons.check_circle,
    'visibility': Icons.visibility,
    'warning_amber': Icons.warning_amber,
    'bar_chart': Icons.bar_chart,
    'emoji_events': Icons.emoji_events,
  };
  return map[name] ?? Icons.spa;
}

int _colorFromHex(String hex) {
  // Stored like "0xFF2E7D32"
  return int.parse(hex.substring(2), radix: 16) | 0xFF000000;
}

// ═══════════════════════════════════════════════════════════════
//  1. KNOWLEDGE-BASED RECOMMENDER  (weight = 50%)
//
//  Selection logic is UNCHANGED from the original implementation:
//    1. If organicOnly=true, only organic treatments are eligible.
//    2. Among eligible treatments, prefer those within budget.
//    3. Fall back to the highest-scored eligible treatment if none
//       fit the budget exactly.
//    4. Severe/high-severity cases skip the budget filter entirely
//       and go straight to the most effective eligible treatment.
//
//  What changed: the treatment pool is now fetched from
//  DatabaseService().getPoolRows(component: 'KB', ...) instead of a
//  literal Dart map.
// ═══════════════════════════════════════════════════════════════

class KnowledgeBasedRecommender {
  static Future<_KnowledgeTreatment> recommend(
    String pathogenType,
    String severity, {
    required bool organicOnly,
    required double budget,
  }) async {
    final poolRows = await DatabaseService().getPoolRows(
      component: 'KB',
      pathogenType: pathogenType,
    );
    debugPrint('🔎 KB lookup: pathogenType=$pathogenType -> ${poolRows.length} rows found');
    final pool = poolRows
        .map((r) => _KnowledgeTreatment(
              treatment: r.treatmentText,
              score: r.score ?? 0.0,
              icon: _iconFromName(r.iconName),
              colorHex: _colorFromHex(r.colorHex),
              isOrganic: r.isOrganic,
              estimatedCost: r.estimatedCostRm ?? 0.0,
            ))
        .toList();

    // SAFETY NET: if the recommendation_pool table is empty (e.g. the
    // CSV asset failed to seed, or the DB was created before the
    // asset/pubspec registration was complete), fail gracefully
    // instead of crashing with "Bad state: No element" on .first below.
    // This should not happen in normal operation — if you see this
    // treatment text in the app, it means the DB seed did not run;
    // reinstall the app (not just flutter clean) to force re-seeding.
    if (pool.isEmpty) {
      return const _KnowledgeTreatment(
        treatment:
            'Recommendation data is still loading. Please restart the app. '
            'If this persists, reinstall the app so the treatment database can re-seed.',
        score: 0.5,
        icon: Icons.hourglass_empty,
        colorHex: 0xFF757575,
        isOrganic: true,
        estimatedCost: 0.0,
      );
    }

    // Step 1: Filter by organic preference
    final eligible = organicOnly
        ? pool.where((t) => t.isOrganic).toList()
        : pool;

    // Step 2: Fall back to full pool if organic filter left nothing
    final candidates = eligible.isNotEmpty ? eligible : pool;

    // Step 3: Severe/high-severity cases skip budget, go straight to
    // the most effective eligible treatment.
    final normalizedSeverity = severity.toLowerCase();
    final isSevere =
        normalizedSeverity == 'severe' || normalizedSeverity == 'high';

    if (isSevere) {
      final sorted = List<_KnowledgeTreatment>.from(candidates)
        ..sort((a, b) => b.score.compareTo(a.score));
      return sorted.first;
    }

    // Step 4: For mild/moderate cases, prefer treatments within budget
    final withinBudget =
        candidates.where((t) => t.estimatedCost <= budget).toList();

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
  final double estimatedCost;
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
//  Selection logic is UNCHANGED: pattern detection over the user's
//  own scan history (samePlantCount, samePathogenCount, chronic
//  pattern, severity) decides which VARIANT of text to show
//  ('systemic' | 'organic_history' | 'default'). What changed: the
//  actual text for each variant is now fetched from the DB instead
//  of switch-case string literals.
// ═══════════════════════════════════════════════════════════════

class ContentBasedRecommender {
  static Future<_ContentResult> recommend({
    required List<ScanRecord> history,
    required String plant,
    required String pathogenType,
    required String severity,
    required bool organicOnly,
    required double budget,
  }) async {
    if (history.isEmpty) {
      final row = await DatabaseService().getPoolRow(
        component: 'CB',
        pathogenType: pathogenType,
        variant: 'default',
      );
      return _ContentResult(
        treatment: row?.treatmentText ?? 'Monitor your plant regularly.',
        score: 0.5,
        icon: _iconFromName(row?.iconName ?? 'spa'),
        colorHex: _colorFromHex(row?.colorHex ?? '0xFF00796B'),
      );
    }

    final samePlantCount = history
        .where((s) => s.plant.toLowerCase() == plant.toLowerCase())
        .length;

    final samePathogenCount = history
        .where((s) =>
            s.pathogenType.toLowerCase() == pathogenType.toLowerCase())
        .length;

    final chronicPattern = history
            .where((s) =>
                s.plant.toLowerCase() == plant.toLowerCase() && !s.isHealthy)
            .length >=
        2;

    final normalizedSeverity = severity.toLowerCase();
    final isSevere =
        normalizedSeverity == 'severe' || normalizedSeverity == 'high';

    double score = 0.5;
    if (samePlantCount > 0) score += 0.2;
    if (samePathogenCount > 0) score += 0.2;
    if (chronicPattern) score += 0.1;
    if (isSevere) score += 0.1;
    score = score.clamp(0.0, 1.0);

    // Decide which variant to fetch — identical branching to the
    // original implementation.
    String variant;
    if (chronicPattern || isSevere) {
      variant = organicOnly ? 'organic_history' : 'systemic';
    } else if (samePathogenCount > 0) {
      variant = 'organic_history';
    } else {
      variant = 'default';
    }

    final row = await DatabaseService().getPoolRow(
      component: 'CB',
      pathogenType: pathogenType,
      variant: variant,
    );

    var treatment = row?.treatmentText ?? 'Monitor your plant regularly.';
    final icon = _iconFromName(row?.iconName ?? 'spa');
    final colorHex = _colorFromHex(row?.colorHex ?? '0xFF00796B');

    // Budget-aware note (unchanged logic).
    if (budget <= 30) {
      treatment +=
          ' (Low-cost option suitable for your RM ${budget.toStringAsFixed(0)} budget.)';
    } else if (budget <= 100) {
      treatment +=
          ' (Within your RM ${budget.toStringAsFixed(0)} treatment budget.)';
    }

    return _ContentResult(
      treatment: treatment,
      score: score,
      icon: icon,
      colorHex: colorHex,
    );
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
//  TERMINOLOGY NOTE (for report/viva defence): "popularity" here is
//  an individual-user frequency proxy — how often a disease category
//  has appeared in THIS user's own scan history — not cross-user
//  popularity in the classic recommender-systems sense. This is a
//  deliberate consequence of the app's offline-first, single-device
//  architecture. State this explicitly in Chapter 3.
//
//  Selection logic UNCHANGED. Only the template text source changed
//  (DB instead of switch-case). The {pct} placeholder in the
//  'prevalent_tip_template' variant is substituted at runtime with
//  the real computed percentage — this was already dynamic in the
//  original code and remains so here.
// ═══════════════════════════════════════════════════════════════

class PopularityBasedRecommender {
  static Future<_PopularityResult> recommend({
    required List<ScanRecord> history,
    required String pathogenType,
  }) async {
    if (history.isEmpty) {
      final row = await DatabaseService().getPoolRow(
        component: 'PB',
        pathogenType: pathogenType,
        variant: 'general_tip',
      );
      return _PopularityResult(
        treatment: row?.treatmentText ?? 'Monitor your plant regularly.',
        score: 0.5,
        icon: _iconFromName(row?.iconName ?? 'bar_chart'),
        colorHex: _colorFromHex(row?.colorHex ?? '0xFF5D4037'),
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
      // Special case, independent of the passed-in pathogenType —
      // explicitly queries the 'None' category, matching how this
      // message was pathogen-agnostic in the original implementation.
      final row = await DatabaseService().getPoolRow(
        component: 'PB',
        pathogenType: 'None',
        variant: 'prevalent_tip_template',
      );
      return _PopularityResult(
        treatment: row?.treatmentText ??
            'Great track record! Your plants are mostly healthy.',
        score: 0.9,
        icon: _iconFromName(row?.iconName ?? 'emoji_events'),
        colorHex: _colorFromHex(row?.colorHex ?? '0xFF00796B'),
      );
    }

    final mostCommon =
        counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

    final matchCount = counts[pathogenType] ?? 0;
    final score = (matchCount / totalDiseased).clamp(0.2, 1.0);

    final isPrevalent = mostCommon == pathogenType;
    final variant = isPrevalent ? 'prevalent_tip_template' : 'general_tip';

    final row = await DatabaseService().getPoolRow(
      component: 'PB',
      pathogenType: pathogenType,
      variant: variant,
    );

    var treatment = row?.treatmentText ?? 'Monitor your plant regularly.';
    if (isPrevalent) {
      final pct = ((matchCount / totalDiseased) * 100).round();
      treatment = treatment.replaceAll('{pct}', '$pct');
    }

    return _PopularityResult(
      treatment: treatment,
      score: score,
      icon: _iconFromName(row?.iconName ?? 'bar_chart'),
      colorHex: _colorFromHex(row?.colorHex ?? '0xFF5D4037'),
    );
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
//  Reads organic_only and budget from SharedPreferences (unchanged).
// ═══════════════════════════════════════════════════════════════

class HybridRecommendationEngine {
  static Future<List<Map<String, dynamic>>> generateRecommendations({
    required String plant,
    required String pathogenType,
    required String severity,
    required String disease,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final organicOnly = prefs.getBool('organic_only') ?? true;
    final budget = prefs.getDouble('budget') ?? 50.0;

    final history = await DatabaseService().getAllScans();

    final knowledgeResult = await KnowledgeBasedRecommender.recommend(
      pathogenType,
      severity,
      organicOnly: organicOnly,
      budget: budget,
    );
    final contentResult = await ContentBasedRecommender.recommend(
      history: history,
      plant: plant,
      pathogenType: pathogenType,
      severity: severity,
      organicOnly: organicOnly,
      budget: budget,
    );
    final popularityResult = await PopularityBasedRecommender.recommend(
      history: history,
      pathogenType: pathogenType,
    );

    final candidates = [
      RecommendationCandidate(
        type: 'Knowledge-Based',
        treatment: knowledgeResult.treatment,
        icon: knowledgeResult.icon,
        colorHex: knowledgeResult.colorHex,
        // Normalizes the 0.70-1.00 tier range to the full 0.0-1.00
        // range before weighting, so all three models genuinely
        // compete for top rank (unchanged from original fix).
        knowledgeScore:
            ((knowledgeResult.score - 0.70) / 0.30).clamp(0.0, 1.0),
        contentScore: 0.0,
        popularityScore: 0.0,
      ),
      RecommendationCandidate(
        type: 'Content-Based',
        treatment: contentResult.treatment,
        icon: contentResult.icon,
        colorHex: contentResult.colorHex,
        knowledgeScore: 0.0,
        contentScore: contentResult.score,
        popularityScore: 0.0,
      ),
      RecommendationCandidate(
        type: 'Popularity-Based',
        treatment: popularityResult.treatment,
        icon: popularityResult.icon,
        colorHex: popularityResult.colorHex,
        knowledgeScore: 0.0,
        contentScore: 0.0,
        popularityScore: popularityResult.score,
      ),
    ];

    final ranked = candidates.map((c) => c.toMap()).toList()
      ..sort((a, b) => (b['hybrid_score'] as double)
          .compareTo(a['hybrid_score'] as double));

    return ranked;
  }
}