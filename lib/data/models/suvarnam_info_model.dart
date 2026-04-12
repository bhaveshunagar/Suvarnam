class SuvarnamInfoModel {
  final String id;
  final String? centerId;
  final String userId;
  final String fullNameMain;
  final String nativePlace;
  final String number;
  final String fullName;
  final String motherName;
  final String whatsappNumber;
  final DateTime dob;
  final double weight;
  final double height;
  final DateTime createdAt;

  SuvarnamInfoModel({
    required this.id,
    this.centerId,
    required this.userId,
    required this.fullNameMain,
    required this.nativePlace,
    required this.number,
    required this.fullName,
    required this.motherName,
    required this.whatsappNumber,
    required this.dob,
    required this.weight,
    required this.height,
    required this.createdAt,
  });

  factory SuvarnamInfoModel.fromJson(Map<String, dynamic> json) {
    return SuvarnamInfoModel(
      id: json['id'],
      centerId: json['center_id'],
      userId: json['user_id'],
      fullNameMain: json['full_name_main'],
      nativePlace: json['native_place'],
      number: json['number'],
      fullName: json['full_name'],
      motherName: json['mother_name'],
      whatsappNumber: json['whatsapp_number'],
      dob: DateTime.parse(json['dob']),
      weight: (json['weight'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      if (centerId != null) 'center_id': centerId,
      'user_id': userId,
      'full_name_main': fullNameMain,
      'native_place': nativePlace,
      'number': number,
      'full_name': fullName,
      'mother_name': motherName,
      'whatsapp_number': whatsappNumber,
      // Just take the date part for 'dob' since it's a DATE column in PG
      'dob': "${dob.year}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}",
      'weight': weight,
      'height': height,
    };
  }

  SuvarnamInfoModel copyWith({
    String? id,
    String? centerId,
    String? userId,
    String? fullNameMain,
    String? nativePlace,
    String? number,
    String? fullName,
    String? motherName,
    String? whatsappNumber,
    DateTime? dob,
    double? weight,
    double? height,
    DateTime? createdAt,
  }) {
    return SuvarnamInfoModel(
      id: id ?? this.id,
      centerId: centerId ?? this.centerId,
      userId: userId ?? this.userId,
      fullNameMain: fullNameMain ?? this.fullNameMain,
      nativePlace: nativePlace ?? this.nativePlace,
      number: number ?? this.number,
      fullName: fullName ?? this.fullName,
      motherName: motherName ?? this.motherName,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      dob: dob ?? this.dob,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
