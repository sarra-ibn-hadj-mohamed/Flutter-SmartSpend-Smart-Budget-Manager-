// Modèle représentant une transaction (dépense ou revenu)
class TransactionModel {
  final int id;
  final String label;
  final double amount;
  final String type;       // 'expense' ou 'income'
  final String category;
  final bool isAnomaly;
  final String? anomalyReason;
  final String date;

  TransactionModel({
    required this.id,
    required this.label,
    required this.amount,
    required this.type,
    required this.category,
    required this.isAnomaly,
    this.anomalyReason,
    required this.date,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id:            json['id'],
      label:         json['label'],
      amount:        (json['amount'] as num).toDouble(),
      type:          json['type'],
      category:      json['category'] ?? 'Divers',
      isAnomaly:     json['is_anomaly'] ?? false,
      anomalyReason: json['anomaly_reason'],
      date:          json['date'] ?? '',
    );
  }

  // Est-ce une dépense ?
  bool get isExpense => type == 'expense';
}
