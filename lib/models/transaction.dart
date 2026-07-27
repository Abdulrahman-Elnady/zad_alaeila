enum TransactionType { earn, redeem }

class Transaction {
  final String id;
  final String customerId;
  final String customerName;
  final String customerCode;
  final TransactionType type;
  final int points;
  final double amount;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerCode,
    required this.type,
    required this.points,
    required this.amount,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'customerName': customerName,
        'customerCode': customerCode,
        'type': type.name,
        'points': points,
        'amount': amount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'],
        customerId: json['customerId'],
        customerName: json['customerName'],
        customerCode: json['customerCode'],
        type: TransactionType.values.firstWhere((e) => e.name == json['type']),
        points: json['points'],
        amount: (json['amount'] as num).toDouble(),
        createdAt: DateTime.parse(json['createdAt']),
      );
}
