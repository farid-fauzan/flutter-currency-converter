class CurrencyPair {
  final int? id;
  final String fromCurrency;
  final String toCurrency;

  CurrencyPair({
    this.id,
    required this.fromCurrency,
    required this.toCurrency,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fromCurrency': fromCurrency,
      'toCurrency': toCurrency,
    };
  }

  factory CurrencyPair.fromMap(Map<String, dynamic> map) {
    return CurrencyPair(
      id: map['id'],
      fromCurrency: map['fromCurrency'],
      toCurrency: map['toCurrency'],
    );
  }

  String get label => '$fromCurrency → $toCurrency';
}
