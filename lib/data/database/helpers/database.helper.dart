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

    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final databasePath = await getDatabasesPath();
    String path = join(databasePath, _dbName);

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