import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/currency_pair.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static const _webKey = 'currency_favorites';

  Future<Database> get _db async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'currency_favorites.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fromCurrency TEXT NOT NULL,
            toCurrency TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertFavorite(CurrencyPair pair) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_webKey) ?? [];
      final id = DateTime.now().millisecondsSinceEpoch;
      list.add(json.encode({
        'id': id,
        'fromCurrency': pair.fromCurrency,
        'toCurrency': pair.toCurrency,
      }));
      await prefs.setStringList(_webKey, list);
      return id;
    }
    final db = await _db;
    return await db.insert('favorites', pair.toMap());
  }

  Future<List<CurrencyPair>> getFavorites() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_webKey) ?? [];
      return list.map((s) {
        final map = json.decode(s) as Map<String, dynamic>;
        return CurrencyPair.fromMap(map);
      }).toList();
    }
    final db = await _db;
    final result = await db.query('favorites');
    return result.map((map) => CurrencyPair.fromMap(map)).toList();
  }

  Future<int> deleteFavorite(int id) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_webKey) ?? [];
      list.removeWhere((s) {
        final map = json.decode(s) as Map<String, dynamic>;
        return map['id'] == id;
      });
      await prefs.setStringList(_webKey, list);
      return 1;
    }
    final db = await _db;
    return await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }
}
