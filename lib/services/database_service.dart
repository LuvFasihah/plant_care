import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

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
      version: 1,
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
      },
    );
  }

  // ── CRUD operations ────────────────────────────────────────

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
