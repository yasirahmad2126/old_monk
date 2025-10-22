enum TransactionType { deposit, withdrawal, gameWin, gameLoss }

class Transaction {
  final int? id;
  final int userId;
  final TransactionType type;
  final double amount;
  final String description;
  final String? transactionId;
  final DateTime createdAt;

  Transaction({
    this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    this.transactionId,
    required this.createdAt,
  });

  // Convert Transaction to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.index,
      'amount': amount,
      'description': description,
      'transaction_id': transactionId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Create Transaction from Map
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      userId: map['user_id'],
      type: TransactionType.values[map['type']],
      amount: map['amount'],
      description: map['description'],
      transactionId: map['transaction_id'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  String get typeString {
    switch (type) {
      case TransactionType.deposit:
        return 'Deposit';
      case TransactionType.withdrawal:
        return 'Withdrawal';
      case TransactionType.gameWin:
        return 'Game Win';
      case TransactionType.gameLoss:
        return 'Game Loss';
    }
  }

  bool get isCredit {
    return type == TransactionType.deposit || type == TransactionType.gameWin;
  }
}
