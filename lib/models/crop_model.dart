import 'crop_health_status.dart';

class CropModel {
  const CropModel({
    required this.id,
    required this.name,
    required this.variety,
    required this.healthStatus,
    required this.daysSincePlanting,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String variety;
  final CropHealthStatus healthStatus;
  final int daysSincePlanting;
  final String imageUrl;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'variety': variety,
        'healthStatus': healthStatus.name,
        'daysSincePlanting': daysSincePlanting,
        'imageUrl': imageUrl,
      };

  factory CropModel.fromJson(Map<String, dynamic> json) => CropModel(
        id: json['id'] as String,
        name: json['name'] as String,
        variety: json['variety'] as String,
        healthStatus: CropHealthStatus.values.byName(json['healthStatus'] as String),
        daysSincePlanting: json['daysSincePlanting'] as int,
        imageUrl: json['imageUrl'] as String? ?? '',
      );
}
