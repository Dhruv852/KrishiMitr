enum TransactionType { credit, debit }

class TransactionHistory {
  final String id;
  final double amount;
  final TransactionType type;
  final String description;
  final DateTime timestamp;

  TransactionHistory({
    required this.id,
    required this.amount,
    required this.type,
    required this.description,
    required this.timestamp,
  });

  factory TransactionHistory.fromJson(Map<String, dynamic> json) {
    return TransactionHistory(
      id: json['id'],
      amount: json['amount'].toDouble(),
      type: json['type'] == 'credit' ? TransactionType.credit : TransactionType.debit,
      description: json['description'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'type': type == TransactionType.credit ? 'credit' : 'debit',
      'description': description,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

