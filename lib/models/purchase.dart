// [ADDED] Purchase model moved from purchases_page.dart for better organization
class Purchase {
  final String businessName;
  final double amount;
  final int pointsEarned;
  final DateTime datePurchased;

  Purchase({
    required this.businessName,
    required this.amount,
    required this.pointsEarned,
    required this.datePurchased,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      businessName: json['name']?.toString() ?? 'Masa & Flame',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      pointsEarned: (json['points'] as num?)?.toInt() ?? 0,
      datePurchased: json['purchased_at'] != null
          ? DateTime.parse(json['purchased_at'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': businessName,
      'amount': amount,
      'points': pointsEarned,
      'purchased_at': datePurchased.toIso8601String(),
    };
  }
}
