import 'dart:io';

import 'package:lotus/data/database/managers/migration.manager.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  final MigrationManager _migrationManager = MigrationManager();
  static const _dbName = "tulip.db";
  static Database? _database;


  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database == null) {
      return _database!;
    }

    _database = await _initDB(_dbName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, filePath);

    return await openDatabase(
      path,
      version: _migrationManager.latestVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      onConfigure: (db) async { // by default fk are disabled on SQLite
        await db.execute("PRAGMA foreign_keys = ON");
      }
    );
  }

  static Future _createDB(Database database, int version) async {
    // Use the migration manager to apply all migrations from version 0
    // This will run the InitialSchema migration (version 1) first
    await instance._migrationManager.migrate(database, 0, version);
  }

  static Future _upgradeDB(Database database, int oldVersion, int newVersion) async {
    await instance._migrationManager.migrate(database, oldVersion, newVersion);
  }

  Future close() async {
    final database = await instance.database;
    database.close();
  }

}