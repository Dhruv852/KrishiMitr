class Transaction {
  final String id;
  final int blockIndex;
  final String timestamp;
  final Map<String, dynamic> data;

  Transaction({
    required this.id,
    required this.blockIndex,
    required this.timestamp,
    required this.data,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? 'unknown',
      blockIndex: json['block_index'],
      timestamp: json['timestamp'],
      data: json['data'],
    );
  }
}

