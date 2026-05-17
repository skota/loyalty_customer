class LoyaltyProgram {
  final int id;
  final String name;
  final String description;
  final num pointsPerDollar;
  final DateTime joinedAt;

  LoyaltyProgram({
    required this.id,
    required this.name,
    required this.description,
    required this.pointsPerDollar,
    required this.joinedAt,
  });

  factory LoyaltyProgram.fromJson(Map<String, dynamic> json) {
    return LoyaltyProgram(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      pointsPerDollar: json['points_per_dollar'] as num,
      joinedAt: DateTime.parse(json['joined_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'points_per_dollar': pointsPerDollar,
      'joined_at': joinedAt.toIso8601String(),
    };
  }
}
