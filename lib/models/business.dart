// [MODIFIED] Removed unused constants.dart import

// [ADDED] Business model moved from home_page.dart for better organization
class Business {
  final int id;
  final String businessName;
  final String address1;
  final String logoPath;
  final String address2;
  final String city;
  final String state;
  final String zipCode;
  final String phone;

  Business({
    required this.businessName,
    required this.address1,
    required this.address2,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.phone,
    required this.logoPath,
    required this.id,
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      businessName: json['businessName'] as String,
      address1: json['address1'] as String,
      address2: json['address2'] as String,
      logoPath: json['logo'] as String? ?? '', // [ADDED] Null safety check
      city: json['city'] as String,
      state: json['state'] as String,
      zipCode: json['zip'] as String,
      phone: json['phone'] as String,
      id: json['teamId'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teamId': id,
      'businessName': businessName,
      'address1': address1,
      'address2': address2,
      'logo': logoPath,
      'city': city,
      'state': state,
      'zip': zipCode,
      'phone': phone,
    };
  }
}
