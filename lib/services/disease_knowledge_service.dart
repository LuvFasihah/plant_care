import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';

// ── DiseaseDetail model ────────────────────────────────────────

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

// ── Loader service ──────────────────────────────────────────────

class DiseaseKnowledgeService {
  DiseaseKnowledgeService._internal();
  static final DiseaseKnowledgeService instance =
      DiseaseKnowledgeService._internal();

  Map<String, DiseaseDetail> _knowledgeBase = {};
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  Map<String, DiseaseDetail> get knowledgeBase => _knowledgeBase;

  /// Loads and parses the CSV asset. Safe to call more than once —
  /// subsequent calls are no-ops once loading has succeeded.
  Future<void> load({
    String assetPath = 'assets/data/disease_knowledge_base.csv',
  }) async {
    if (_isLoaded) return;

    final raw = await rootBundle.loadString(assetPath);
    final rows = const CsvToListConverter(eol: '\n').convert(raw);

    if (rows.isEmpty) {
      _isLoaded = true;
      return;
    }

    final header = rows.first.map((h) => h.toString()).toList();
    final dataRows = rows.skip(1);

    List<String> splitList(dynamic v) {
      final s = (v ?? '').toString();
      if (s.isEmpty) return [];
      return s
          .split(' | ')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final map = <String, DiseaseDetail>{};
    for (final row in dataRows) {
      if (row.length < header.length) continue; // skip malformed rows

      final rowMap = <String, dynamic>{};
      for (var i = 0; i < header.length; i++) {
        rowMap[header[i]] = row[i];
      }

      final label = (rowMap['disease_label'] ?? '').toString();
      if (label.isEmpty) continue;

      map[label] = DiseaseDetail(
        displayName: (rowMap['display_name'] ?? '').toString(),
        plant: (rowMap['plant'] ?? '').toString(),
        pathogenType: (rowMap['pathogen_type'] ?? '').toString(),
        severity: (rowMap['severity'] ?? '').toString(),
        isHealthy:
            (rowMap['is_healthy'] ?? '').toString().toLowerCase() == 'true',
        description: (rowMap['description'] ?? '').toString(),
        howItSpreads: (rowMap['how_it_spreads'] ?? '').toString(),
        treatmentSteps: splitList(rowMap['treatment_steps']),
        preventionTips: splitList(rowMap['prevention_tips']),
      );
    }

    _knowledgeBase = map;
    _isLoaded = true;
  }
}

// ── Lookup helper ───────────────────────────────────────────────
//
// Same signature/behaviour as the old getDetail() that lived in
// result_screen.dart — kept here so existing callers (e.g. your
// scan/diagnose flow) don't need to change how they call it, only
// where they import it from.

DiseaseDetail getDetail(
  String label, {
  required String displayName,
  required String plant,
  required String pathogenType,
  required String severity,
  required bool isHealthy,
  // Kept optional for backward compatibility with existing call sites.
  // No longer used to populate DiseaseDetail — recommendations are
  // fetched live by HybridRecommendationEngine instead.
  List<Map<String, dynamic>> recommendations = const [],
}) {
  final kb = DiseaseKnowledgeService.instance.knowledgeBase;
  return kb[label] ??
      DiseaseDetail(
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