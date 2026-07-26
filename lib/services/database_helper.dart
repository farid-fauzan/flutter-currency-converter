import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/currency_pair.dart';
import '../models/conversion_history.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static const _favKey = 'currency_favorites';
  static const _histKey = 'conversion_history';

  Future<Database> get _db async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'currency_favorites.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fromCurrency TEXT NOT NULL,
            toCurrency TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE conversion_history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fromCurrency TEXT NOT NULL,
            toCurrency TEXT NOT NULL,
            amount REAL NOT NULL,
            result REAL NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS conversion_history(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              fromCurrency TEXT NOT NULL,
              toCurrency TEXT NOT NULL,
              amount REAL NOT NULL,
              result REAL NOT NULL,
              date TEXT NOT NULL
            )
          ''');
        }
      },
    );
  }

  Future<int> insertFavorite(CurrencyPair pair) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_favKey) ?? [];
      final id = DateTime.now().millisecondsSinceEpoch;
      list.add(json.encode({
        'id': id,
        'fromCurrency': pair.fromCurrency,
        'toCurrency': pair.toCurrency,
      }));
      await prefs.setStringList(_favKey, list);
      return id;
    }
    final db = await _db;
    return await db.insert('favorites', pair.toMap());
  }

  Future<List<CurrencyPair>> getFavorites() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_favKey) ?? [];
      return list.map((s) => CurrencyPair.fromMap(json.decode(s))).toList();
    }
    final db = await _db;
    final result = await db.query('favorites');
    return result.map((map) => CurrencyPair.fromMap(map)).toList();
  }

  Future<int> deleteFavorite(int id) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_favKey) ?? [];
      list.removeWhere((s) => (json.decode(s) as Map)['id'] == id);
      await prefs.setStringList(_favKey, list);
      return 1;
    }
    final db = await _db;
    return await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertHistory(ConversionHistory h) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_histKey) ?? [];
      final id = DateTime.now().millisecondsSinceEpoch;
      list.insert(0, json.encode({...h.toMap(), 'id': id}));
      if (list.length > 20) list.removeLast();
      await prefs.setStringList(_histKey, list);
      return id;
    }
    final db = await _db;
    return await db.insert('conversion_history', h.toMap());
  }

  Future<List<ConversionHistory>> getHistory() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_histKey) ?? [];
      return list
          .map((s) => ConversionHistory.fromMap(json.decode(s)))
          .toList();
    }
    final db = await _db;
    final result = await db.query(
      'conversion_history',
      orderBy: 'id DESC',
      limit: 20,
    );
    return result.map((map) => ConversionHistory.fromMap(map)).toList();
  }

  Future<void> deleteHistory(int id) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_histKey) ?? [];
      list.removeWhere((s) => (json.decode(s) as Map)['id'] == id);
      await prefs.setStringList(_histKey, list);
      return;
    }
    final db = await _db;
    await db.delete('conversion_history', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearHistory() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_histKey);
      return;
    }
    final db = await _db;
    await db.delete('conversion_history');
  }
}
