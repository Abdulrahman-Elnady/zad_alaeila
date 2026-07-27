class Customer {
  final String id;
  final String code;
  String name;
  String phone;
  int points;
  final DateTime joinedAt;

  Customer({
    required this.id,
    required this.code,
    required this.name,
    required this.phone,
    this.points = 0,
    required this.joinedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'phone': phone,
        'points': points,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json['id'],
        code: json['code'],
        name: json['name'],
        phone: json['phone'],
        points: json['points'] ?? 0,
        joinedAt: DateTime.parse(json['joinedAt']),
      );
}
