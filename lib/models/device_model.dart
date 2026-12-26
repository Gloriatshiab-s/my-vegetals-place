class DeviceModel {
  const DeviceModel({
    required this.id,
    required this.serialNumber,
    required this.alias,
    required this.parcelId,
    required this.batteryPercent,
    required this.isOnline,
  });

  final String id;
  final String serialNumber;
  final String alias;
  final String parcelId;
  final int batteryPercent;
  final bool isOnline;

  DeviceModel copyWith({
    String? alias,
    String? parcelId,
    bool? isOnline,
    int? batteryPercent,
  }) {
    return DeviceModel(
      id: id,
      serialNumber: serialNumber,
      alias: alias ?? this.alias,
      parcelId: parcelId ?? this.parcelId,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'serialNumber': serialNumber,
        'alias': alias,
        'parcelId': parcelId,
        'batteryPercent': batteryPercent,
        'isOnline': isOnline,
      };
}
