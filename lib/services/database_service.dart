import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';

// ── Scan Record model ──────────────────────────────────────────

class ScanRecord {
  final int? id;
  final String plant;
  final String disease;
  final String displayName;
  final double confidence;
  final String pathogenType;
  final String severity;
  final bool isHealthy;
  final String imagePath;
  final DateTime scannedAt;

  ScanRecord({
    this.id,
    required this.plant,
    required this.disease,
    required this.displayName,
    required this.confidence,
    required this.pathogenType,
    required this.severity,
    required this.isHealthy,
    required this.imagePath,
    required this.scannedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'plant': plant,
        'disease': disease,
        'display_name': displayName,
        'confidence': confidence,
        'pathogen_type': pathogenType,
        'severity': severity,
        'is_healthy': isHealthy ? 1 : 0,
        'image_path': imagePath,
        'scanned_at': scannedAt.toIso8601String(),
      };

  factory ScanRecord.fromMap(Map<String, dynamic> map) => ScanRecord(
        id: map['id'] as int?,
        plant: map['plant'] as String,
        disease: map['disease'] as String,
        displayName: map['display_name'] as String,
        confidence: map['confidence'] as double,
        pathogenType: map['pathogen_type'] as String,
        severity: map['severity'] as String,
        isHealthy: (map['is_healthy'] as int) == 1,
        imagePath: map['image_path'] as String,
        scannedAt: DateTime.parse(map['scanned_at'] as String),
      );

  String get timeAgo {
    final diff = DateTime.now().difference(scannedAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} weeks ago';
    return '${(diff.inDays / 30).floor()} months ago';
  }
}

// ── Recommendation Pool Row model ──────────────────────────────
//
// Replaces the literal _treatmentPool / switch-case strings that
// used to live inside recommendation_engine.dart. Content is
// identical to what was there before — only its location changed,
// from Dart source code to this queryable table, seeded from
// assets/data/recommendation_pool.csv.

class RecommendationPoolRow {
  final int id;
  final String component; // 'KB' | 'CB' | 'PB'
  final String pathogenType; // 'Fungal' | 'Bacterial' | 'Viral' | 'Pest' | 'None'
  final String variant; // e.g. 'primary', 'organic_alt', 'cultural', 'systemic', ...
  final String treatmentText;
  final double? score; // used by KB tiers only
  final bool isOrganic;
  final double? estimatedCostRm; // used by KB tiers only
  final String iconName;
  final String colorHex;

  RecommendationPoolRow({
    required this.id,
    required this.component,
    required this.pathogenType,
    required this.variant,
    required this.treatmentText,
    required this.score,
    required this.isOrganic,
    required this.estimatedCostRm,
    required this.iconName,
    required this.colorHex,
  });

  factory RecommendationPoolRow.fromMap(Map<String, dynamic> m) =>
      RecommendationPoolRow(
        id: m['id'] as int,
        component: m['component'] as String,
        pathogenType: m['pathogen_type'] as String,
        variant: m['variant'] as String,
        treatmentText: m['treatment_text'] as String,
        score: m['score'] == null ? null : (m['score'] as num).toDouble(),
        isOrganic: (m['is_organic'] as int) == 1,
        estimatedCostRm: m['estimated_cost_rm'] == null
            ? null
            : (m['estimated_cost_rm'] as num).toDouble(),
        iconName: m['icon_name'] as String,
        colorHex: m['color_hex'] as String,
      );
}

// ── Database service ───────────────────────────────────────────

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'plantcare.db');

    return await openDatabase(
      path,
      version: 2, 
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE scans (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            plant TEXT NOT NULL,
            disease TEXT NOT NULL,
            display_name TEXT NOT NULL,
            confidence REAL NOT NULL,
            pathogen_type TEXT NOT NULL,
            severity TEXT NOT NULL,
            is_healthy INTEGER NOT NULL,
            image_path TEXT NOT NULL,
            scanned_at TEXT NOT NULL
          )
        ''');
        await _createRecommendationPoolTable(db);
        await _seedRecommendationPoolFromCsv(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createRecommendationPoolTable(db);
          await _seedRecommendationPoolFromCsv(db);
        }
      },
    );
  }

  Future<void> _createRecommendationPoolTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS recommendation_pool (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        component TEXT NOT NULL,
        pathogen_type TEXT NOT NULL,
        variant TEXT NOT NULL,
        treatment_text TEXT NOT NULL,
        score REAL,
        is_organic INTEGER NOT NULL,
        estimated_cost_rm REAL,
        icon_name TEXT NOT NULL,
        color_hex TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_pool_lookup ON recommendation_pool (component, pathogen_type)',
    );
  }

  
  Future<void> _seedRecommendationPoolFromCsv(Database db) async {
    final raw =
        await rootBundle.loadString('assets/data/recommendation_pool.csv');
    final rows = const CsvToListConverter(eol: '\n').convert(raw);

    final header = rows.first.map((h) => h.toString()).toList();
    final dataRows = rows.skip(1);

    final batch = db.batch();
    for (final row in dataRows) {
      final map = <String, dynamic>{};
      for (var i = 0; i < header.length; i++) {
        map[header[i]] = row[i];
      }

      final organicRaw = (map['is_organic'] ?? '').toString().toUpperCase();
      final isOrganic = organicRaw == 'TRUE' ? 1 : 0;

      double? parseOrNull(dynamic v) {
        final s = (v ?? '').toString().trim();
        if (s.isEmpty) return null;
        return double.tryParse(s);
      }

      batch.insert('recommendation_pool', {
        'component': map['component'],
        'pathogen_type': map['pathogen_type'],
        'variant': map['variant'],
        'treatment_text': map['treatment_text'],
        'score': parseOrNull(map['score']),
        'is_organic': isOrganic,
        'estimated_cost_rm': parseOrNull(map['estimated_cost_rm']),
        'icon_name': map['icon_name'],
        'color_hex': map['color_hex'],
      });
    }
    await batch.commit(noResult: true);
  }

  /// Queries the recommendation_pool table for a given component
  /// ('KB' | 'CB' | 'PB') and pathogen type. Falls back to the
  /// 'None' category if the requested pathogenType has no rows,
  /// mirroring the old `_treatmentPool[pathogenType] ?? _treatmentPool['None']!`
  /// fallback behavior.
  Future<List<RecommendationPoolRow>> getPoolRows({
    required String component,
    required String pathogenType,
  }) async {
    final db = await database;
    var maps = await db.query(
      'recommendation_pool',
      where: 'component = ? AND pathogen_type = ?',
      whereArgs: [component, pathogenType],
    );
    if (maps.isEmpty) {
      maps = await db.query(
        'recommendation_pool',
        where: 'component = ? AND pathogen_type = ?',
        whereArgs: [component, 'None'],
      );
    }
    return maps.map((m) => RecommendationPoolRow.fromMap(m)).toList();
  }

  /// Queries a single exact row by component + pathogenType + variant.
  /// Used by ContentBasedRecommender and PopularityBasedRecommender,
  /// which (unlike KB) need one specific template string rather than
  /// a whole tiered pool.
  Future<RecommendationPoolRow?> getPoolRow({
    required String component,
    required String pathogenType,
    required String variant,
  }) async {
    final db = await database;
    var maps = await db.query(
      'recommendation_pool',
      where: 'component = ? AND pathogen_type = ? AND variant = ?',
      whereArgs: [component, pathogenType, variant],
    );
    if (maps.isEmpty) {
      maps = await db.query(
        'recommendation_pool',
        where: 'component = ? AND pathogen_type = ? AND variant = ?',
        whereArgs: [component, 'None', variant],
      );
    }
    if (maps.isEmpty) return null;
    return RecommendationPoolRow.fromMap(maps.first);
  }

  // ── CRUD operations (scans) ────────────────────────────────

  Future<int> insertScan(ScanRecord record) async {
    final db = await database;
    return await db.insert(
      'scans',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ScanRecord>> getAllScans() async {
    final db = await database;
    final maps = await db.query(
      'scans',
      orderBy: 'scanned_at DESC',
    );
    return maps.map((m) => ScanRecord.fromMap(m)).toList();
  }

  Future<int> getTotalScans() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM scans');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getDiseasedCount() async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM scans WHERE is_healthy = 0');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getHealthyCount() async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM scans WHERE is_healthy = 1');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<ScanRecord>> getRecentScans({int limit = 5}) async {
    final db = await database;
    final maps = await db.query(
      'scans',
      orderBy: 'scanned_at DESC',
      limit: limit,
    );
    return maps.map((m) => ScanRecord.fromMap(m)).toList();
  }

  Future<void> deleteScan(int id) async {
    final db = await database;
    await db.delete('scans', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('scans');
  }
}