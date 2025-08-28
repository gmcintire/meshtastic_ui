class Node {
  final String nodeId;
  final String? name;
  final double? latitude;
  final double? longitude;
  final double? altitude;
  final int? batteryLevel;
  final DateTime lastHeard;
  final int? rssi;
  final double? snr;
  final String? deviceMetrics;
  final bool isOnline;
  final NodeRole role;
  
  Node({
    required this.nodeId,
    this.name,
    this.latitude,
    this.longitude,
    this.altitude,
    this.batteryLevel,
    required this.lastHeard,
    this.rssi,
    this.snr,
    this.deviceMetrics,
    this.isOnline = false,
    this.role = NodeRole.client,
  });
  
  bool get hasPosition => latitude != null && longitude != null;
  
  Node copyWith({
    String? nodeId,
    String? name,
    double? latitude,
    double? longitude,
    double? altitude,
    int? batteryLevel,
    DateTime? lastHeard,
    int? rssi,
    double? snr,
    String? deviceMetrics,
    bool? isOnline,
    NodeRole? role,
  }) {
    return Node(
      nodeId: nodeId ?? this.nodeId,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      altitude: altitude ?? this.altitude,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      lastHeard: lastHeard ?? this.lastHeard,
      rssi: rssi ?? this.rssi,
      snr: snr ?? this.snr,
      deviceMetrics: deviceMetrics ?? this.deviceMetrics,
      isOnline: isOnline ?? this.isOnline,
      role: role ?? this.role,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'nodeId': nodeId,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'altitude': altitude,
    'batteryLevel': batteryLevel,
    'lastHeard': lastHeard.toIso8601String(),
    'rssi': rssi,
    'snr': snr,
    'deviceMetrics': deviceMetrics,
    'isOnline': isOnline,
    'role': role.index,
  };
  
  factory Node.fromJson(Map<String, dynamic> json) {
    return Node(
      nodeId: json['nodeId'],
      name: json['name'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      altitude: json['altitude']?.toDouble(),
      batteryLevel: json['batteryLevel'],
      lastHeard: DateTime.parse(json['lastHeard']),
      rssi: json['rssi'],
      snr: json['snr']?.toDouble(),
      deviceMetrics: json['deviceMetrics'],
      isOnline: json['isOnline'] ?? false,
      role: NodeRole.values[json['role'] ?? 0],
    );
  }
}

enum NodeRole {
  client,
  clientMute,
  router,
  routerClient,
  repeater,
  tracker,
  sensor
}