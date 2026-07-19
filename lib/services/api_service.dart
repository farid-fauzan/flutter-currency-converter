import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _base =
      'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1';

  // Ambil daftar semua mata uang yang tersedia
  Future<Map<String, String>> getCurrencies() async {
    final response = await http.get(Uri.parse('$_base/currencies.json'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      // Kode mata uang di-return uppercase, hanya ambil yang 3 huruf (fiat)
      return Map.fromEntries(
        data.entries
            .where((e) => e.key.length == 3)
            .map((e) => MapEntry(e.key.toUpperCase(), e.value.toString())),
      );
    } else {
      throw Exception('Gagal mengambil daftar mata uang');
    }
  }

  // Konversi nominal dari satu mata uang ke mata uang lain
  Future<double> convertCurrency({
    required String from,
    required String to,
    required double amount,
  }) async {
    final fromLower = from.toLowerCase();
    final toLower = to.toLowerCase();
    final url = Uri.parse('$_base/currencies/$fromLower.json');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final rates = data[fromLower] as Map<String, dynamic>;
      final rate = (rates[toLower] as num).toDouble();
      return rate * amount;
    } else {
      throw Exception('Gagal melakukan konversi mata uang');
    }
  }
}
