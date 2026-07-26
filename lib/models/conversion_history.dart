class ConversionHistory {
  final int? id;
  final String fromCurrency;
  final String toCurrency;
  final double amount;
  final double result;
  final String date;

  ConversionHistory({
    this.id,
    required this.fromCurrency,
    required this.toCurrency,
    required this.amount,
    required this.result,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fromCurrency': fromCurrency,
        'toCurrency': toCurrency,
        'amount': amount,
        'result': result,
        'date': date,
      };

  factory ConversionHistory.fromMap(Map<String, dynamic> map) =>
      ConversionHistory(
        id: map['id'],
        fromCurrency: map['fromCurrency'],
        toCurrency: map['toCurrency'],
        amount: (map['amount'] as num).toDouble(),
        result: (map['result'] as num).toDouble(),
        date: map['date'],
      );
}
