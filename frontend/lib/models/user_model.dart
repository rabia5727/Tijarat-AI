class UserModel {
  final String phone;
  final String? fullName;
  final String? businessName;
  final String? city;
  final String? businessType;

  UserModel({
    required this.phone,
    this.fullName,
    this.businessName,
    this.city,
    this.businessType,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'fullName': fullName,
      'businessName': businessName,
      'city': city,
      'businessType': businessType,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      phone: json['phone'],
      fullName: json['fullName'],
      businessName: json['businessName'],
      city: json['city'],
      businessType: json['businessType'],
    );
  }
}
