import 'package:flutter/foundation.dart';
import '../models/currency_pair.dart';
import '../models/conversion_history.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

class CurrencyProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Map<String, String> _currencies = {};
  List<CurrencyPair> _favorites = [];
  List<ConversionHistory> _history = [];

  String fromCurrency = 'USD';
  String toCurrency = 'IDR';
  double amount = 1;
  double? result;

  bool isLoading = false;
  String? errorMessage;

  Map<String, String> get currencies => _currencies;
  List<CurrencyPair> get favorites => _favorites;
  List<ConversionHistory> get history => _history;

  Future<void> init() async {
    await loadCurrencies();
    await loadFavorites();
    await loadHistory();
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
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      result = await _apiService.convertCurrency(
        from: fromCurrency,
        to: toCurrency,
        amount: amount,
      );

      final now = DateTime.now();
      final dateStr =
          '${now.day} ${_monthName(now.month)} ${now.year}, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      await _dbHelper.insertHistory(ConversionHistory(
        fromCurrency: fromCurrency,
        toCurrency: toCurrency,
        amount: amount,
        result: result!,
        date: dateStr,
      ));
      await loadHistory();
    } catch (e) {
      errorMessage = 'Gagal melakukan konversi. Cek koneksi internet.';
      result = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _monthName(int month) {
    const m = [
      'Jan','Feb','Mar','Apr','Mei','Jun',
      'Jul','Agu','Sep','Okt','Nov','Des'
    ];
    return m[month - 1];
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
        (fav) =>
            fav.fromCurrency == fromCurrency &&
            fav.toCurrency == toCurrency,
      );
      if (exists) return;
      final pair =
          CurrencyPair(fromCurrency: fromCurrency, toCurrency: toCurrency);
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

  Future<void> loadHistory() async {
    try {
      _history = await _dbHelper.getHistory();
    } catch (_) {
      _history = [];
    }
    notifyListeners();
  }

  Future<void> removeHistory(int id) async {
    try {
      await _dbHelper.deleteHistory(id);
      await loadHistory();
    } catch (_) {}
  }

  Future<void> clearHistory() async {
    try {
      await _dbHelper.clearHistory();
      _history = [];
      notifyListeners();
    } catch (_) {}
  }
}
