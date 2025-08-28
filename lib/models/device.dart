class MeshtasticDevice {
  final String id;
  final String name;
  final String? macAddress;
  final int? batteryLevel;
  final bool isConnected;
  final DateTime lastSeen;
  final DeviceType deviceType;
  final String? firmwareVersion;
  final String? region;
  
  MeshtasticDevice({
    required this.id,
    required this.name,
    this.macAddress,
    this.batteryLevel,
    this.isConnected = false,
    required this.lastSeen,
    this.deviceType = DeviceType.unknown,
    this.firmwareVersion,
    this.region,
  });
  
  MeshtasticDevice copyWith({
    String? id,
    String? name,
    String? macAddress,
    int? batteryLevel,
    bool? isConnected,
    DateTime? lastSeen,
    DeviceType? deviceType,
    String? firmwareVersion,
    String? region,
  }) {
    return MeshtasticDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      macAddress: macAddress ?? this.macAddress,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      isConnected: isConnected ?? this.isConnected,
      lastSeen: lastSeen ?? this.lastSeen,
      deviceType: deviceType ?? this.deviceType,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      region: region ?? this.region,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'macAddress': macAddress,
    'batteryLevel': batteryLevel,
    'isConnected': isConnected,
    'lastSeen': lastSeen.toIso8601String(),
    'deviceType': deviceType.index,
    'firmwareVersion': firmwareVersion,
    'region': region,
  };
  
  factory MeshtasticDevice.fromJson(Map<String, dynamic> json) {
    return MeshtasticDevice(
      id: json['id'],
      name: json['name'],
      macAddress: json['macAddress'],
      batteryLevel: json['batteryLevel'],
      isConnected: json['isConnected'] ?? false,
      lastSeen: DateTime.parse(json['lastSeen']),
      deviceType: DeviceType.values[json['deviceType'] ?? 0],
      firmwareVersion: json['firmwareVersion'],
      region: json['region'],
    );
  }
}

enum DeviceType {
  unknown,
  tbeam,
  tlora,
  techo,
  rak4631,
  heltec,
  wiphone,
  custom
}