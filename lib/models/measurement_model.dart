class MeasurementModel {
  const MeasurementModel({
    required this.timestamp,
    required this.humidityPercent,
    required this.temperatureCelsius,
    required this.soilPH,
  });

  final DateTime timestamp;
  final double humidityPercent;
  final double temperatureCelsius;
  final double soilPH;

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'humidityPercent': humidityPercent,
        'temperatureCelsius': temperatureCelsius,
        'soilPH': soilPH,
      };

  factory MeasurementModel.fromJson(Map<String, dynamic> json) => MeasurementModel(
        timestamp: DateTime.parse(json['timestamp'] as String),
        humidityPercent: (json['humidityPercent'] as num).toDouble(),
        temperatureCelsius: (json['temperatureCelsius'] as num).toDouble(),
        soilPH: (json['soilPH'] as num).toDouble(),
      );
}
