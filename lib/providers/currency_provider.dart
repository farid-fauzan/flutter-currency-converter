import 'package:flutter/foundation.dart';
import '../models/currency_pair.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

class CurrencyProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Map<String, String> _currencies = {};
  List<CurrencyPair> _favorites = [];

  String fromCurrency = 'USD';
  String toCurrency = 'IDR';
  double amount = 1;
  double? result;

  bool isLoading = false;
  String? errorMessage;

  Map<String, String> get currencies => _currencies;
  List<CurrencyPair> get favorites => _favorites;

  // Dipanggil sekali waktu app dibuka
  Future<void> init() async {
    await loadCurrencies();
    await loadFavorites();
  }

  Future<void> loadCurrencies() async {
    try {
      isLoading = true;
      notifyListeners();
      _currencies = await _apiService.getCurrencies();
      errorMessage = null;
    } catch (e) {
      errorMessage = 'Gagal memuat daftar mata uang. Cek koneksi internet.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> convert() async {
    if (amount <= 0) {
      errorMessage = 'Nominal harus lebih dari 0';
      notifyListeners();
      return;
    }

    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      result = await _apiService.convertCurrency(
        from: fromCurrency,
        to: toCurrency,
        amount: amount,
      );
    } catch (e) {
      errorMessage = 'Gagal melakukan konversi. Cek koneksi internet.';
      result = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setFromCurrency(String value) {
    fromCurrency = value;
    notifyListeners();
  }

  void setToCurrency(String value) {
    toCurrency = value;
    notifyListeners();
  }

  void setAmount(double value) {
    amount = value;
    notifyListeners();
  }

  void swapCurrencies() {
    final temp = fromCurrency;
    fromCurrency = toCurrency;
    toCurrency = temp;
    notifyListeners();
  }

  // ----- Bagian Favorit (Database Lokal) -----

  Future<void> loadFavorites() async {
    try {
      _favorites = await _dbHelper.getFavorites();
    } catch (_) {
      _favorites = [];
    }
    notifyListeners();
  }

  Future<void> addFavorite() async {
    try {
      final exists = _favorites.any(
        (fav) => fav.fromCurrency == fromCurrency && fav.toCurrency == toCurrency,
      );
      if (exists) return;

      final pair = CurrencyPair(fromCurrency: fromCurrency, toCurrency: toCurrency);
      await _dbHelper.insertFavorite(pair);
      await loadFavorites();
    } catch (_) {}
  }

  Future<void> removeFavorite(int id) async {
    try {
      await _dbHelper.deleteFavorite(id);
      await loadFavorites();
    } catch (_) {}
  }

  void selectFavorite(CurrencyPair pair) {
    fromCurrency = pair.fromCurrency;
    toCurrency = pair.toCurrency;
    notifyListeners();
  }
}
