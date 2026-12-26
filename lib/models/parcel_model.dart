import 'crop_model.dart';
import 'measurement_model.dart';

class ParcelModel {
  const ParcelModel({
    required this.id,
    required this.name,
    required this.location,
    required this.surfaceSquareMeters,
    required this.crop,
    required this.humidityPercent,
    required this.temperatureCelsius,
    required this.soilPH,
    required this.measurements,
  });

  final String id;
  final String name;
  final String location;
  final double surfaceSquareMeters;
  final CropModel crop;
  final double humidityPercent;
  final double temperatureCelsius;
  final double soilPH;
  final List<MeasurementModel> measurements;

  ParcelModel copyWith({
    CropModel? crop,
    double? humidityPercent,
    double? temperatureCelsius,
    double? soilPH,
  }) {
    return ParcelModel(
      id: id,
      name: name,
      location: location,
      surfaceSquareMeters: surfaceSquareMeters,
      crop: crop ?? this.crop,
      humidityPercent: humidityPercent ?? this.humidityPercent,
      temperatureCelsius: temperatureCelsius ?? this.temperatureCelsius,
      soilPH: soilPH ?? this.soilPH,
      measurements: measurements,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'surfaceSquareMeters': surfaceSquareMeters,
        'crop': crop.toJson(),
        'humidityPercent': humidityPercent,
        'temperatureCelsius': temperatureCelsius,
        'soilPH': soilPH,
        'measurements': measurements.map((m) => m.toJson()).toList(),
      };
}
