class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.commune,
    required this.preferredLanguage,
    this.email = '',
    this.latitude,
    this.longitude,
  });

  final String id;
  final String fullName;
  final String phone;
  final String commune;
  final String preferredLanguage;
  final String email;
  final double? latitude;
  final double? longitude;

  String get firstName => fullName.split(' ').first;

  String get locationLabel =>
      commune.trim().isEmpty ? 'Adresse à renseigner' : commune.trim();

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? commune,
    String? preferredLanguage,
    String? email,
    double? latitude,
    double? longitude,
    bool clearLocation = false,
  }) =>
      UserModel(
        id: id,
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        commune: commune ?? this.commune,
        preferredLanguage: preferredLanguage ?? this.preferredLanguage,
        email: email ?? this.email,
        latitude: clearLocation ? null : latitude ?? this.latitude,
        longitude: clearLocation ? null : longitude ?? this.longitude,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'phone': phone,
        'commune': commune,
        'preferredLanguage': preferredLanguage,
        'email': email,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        phone: json['phone'] as String,
        commune: json['commune'] as String,
        preferredLanguage: json['preferredLanguage'] as String,
        email: json['email'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
      );
}
