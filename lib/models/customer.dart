class Customer {
  final int id;
  final String name;
  final String deviceId;
  final int pointsBalance;

  Customer({
    required this.id,
    required this.name,
    required this.deviceId,
    required this.pointsBalance,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'Unknown',
      deviceId: json['device_id']?.toString() ?? '',
      pointsBalance: (json['points'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'device_id': deviceId,
      'points': pointsBalance,
    };
  }
}
