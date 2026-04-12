class CenterModel {
  final String id;
  final String name;
  final String helperName;
  final String centerNumber;
  final String address;
  final String city;
  final DateTime createdAt;

  CenterModel({
    required this.id,
    required this.name,
    required this.helperName,
    required this.centerNumber,
    required this.address,
    required this.city,
    required this.createdAt,
  });

  factory CenterModel.fromJson(Map<String, dynamic> json) {
    return CenterModel(
      id: json['id'],
      name: json['name'] ?? '',
      helperName: json['helper_name'] ?? '',
      centerNumber: json['center_number'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'helper_name': helperName,
      'center_number': centerNumber,
      'address': address,
      'city': city,
    };
  }
}
