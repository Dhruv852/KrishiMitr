class Block {
  final int index;
  final String hash;
  final String previousHash;
  final String timestamp;
  final int transactionCount;

  Block({
    required this.index,
    required this.hash,
    required this.previousHash,
    required this.timestamp,
    required this.transactionCount,
  });

  factory Block.fromJson(Map<String, dynamic> json) {
    return Block(
      index: json['index'],
      hash: json['hash'],
      previousHash: json['previous_hash'],
      timestamp: json['timestamp'],
      transactionCount: json['transactions'].length,
    );
  }
}

