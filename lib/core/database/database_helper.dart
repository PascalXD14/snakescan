import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../data/models/prediction_result_model.dart';
import '../../data/models/snake_info_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('snakescan.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // If running on desktop (Windows/Linux/macOS), initialize FFI
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // 1. Table prediction_history (Proposal specification)
    await db.execute('''
      CREATE TABLE prediction_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_path TEXT NOT NULL,
        label TEXT NOT NULL,
        confidence REAL NOT NULL,
        model_version TEXT NOT NULL,
        created_at TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        notes TEXT
      )
    ''');

    // 2. Table snake_info (Proposal specification)
    await db.execute('''
      CREATE TABLE snake_info (
        id INTEGER PRIMARY KEY,
        nama_umum TEXT NOT NULL,
        nama_ilmiah TEXT,
        kategori TEXT NOT NULL,
        tingkat_bahaya TEXT,
        jenis_bisa TEXT,
        ciri_visual TEXT NOT NULL,
        habitat TEXT,
        penanganan_pertama TEXT NOT NULL,
        image_asset TEXT
      )
    ''');

    // 3. Table model_meta (Proposal specification)
    await db.execute('''
      CREATE TABLE model_meta (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        version TEXT NOT NULL,
        accuracy REAL NOT NULL,
        f1_score REAL NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Populate initial model_meta
    await db.insert('model_meta', {
      'version': 'v1.2-pso',
      'accuracy': 0.918,
      'f1_score': 0.912,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // --- History CRUD ---
  Future<int> insertPrediction(PredictionResultModel item) async {
    final db = await database;
    return await db.insert('prediction_history', item.toMap());
  }

  Future<List<PredictionResultModel>> getAllPredictions() async {
    final db = await database;
    final results = await db.query(
      'prediction_history',
      orderBy: 'created_at DESC',
    );
    return results.map((m) => PredictionResultModel.fromMap(m)).toList();
  }

  Future<int> deletePrediction(int id) async {
    final db = await database;
    return await db.delete(
      'prediction_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearPredictions() async {
    final db = await database;
    return await db.delete('prediction_history');
  }

  Future<int> markAsSynced(int id) async {
    final db = await database;
    return await db.update(
      'prediction_history',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Snake Info CRUD ---
  Future<int> insertSnakeInfo(SnakeInfoModel info) async {
    final db = await database;
    return await db.insert(
      'snake_info',
      info.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SnakeInfoModel>> getAllSnakeInfo() async {
    final db = await database;
    final results = await db.query('snake_info', orderBy: 'kategori ASC, nama_umum ASC');
    return results.map((m) => SnakeInfoModel.fromMap(m)).toList();
  }
}
