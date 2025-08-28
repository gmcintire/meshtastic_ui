class Telemetry {
  final String nodeId;
  final DateTime timestamp;
  final double? temperature;
  final double? humidity;
  final double? pressure;
  final double? voltage;
  final double? current;
  final int? airUtilization;
  final int? channelUtilization;
  final double? uptime;
  
  Telemetry({
    required this.nodeId,
    required this.timestamp,
    this.temperature,
    this.humidity,
    this.pressure,
    this.voltage,
    this.current,
    this.airUtilization,
    this.channelUtilization,
    this.uptime,
  });
  
  Map<String, dynamic> toJson() => {
    'nodeId': nodeId,
    'timestamp': timestamp.toIso8601String(),
    'temperature': temperature,
    'humidity': humidity,
    'pressure': pressure,
    'voltage': voltage,
    'current': current,
    'airUtilization': airUtilization,
    'channelUtilization': channelUtilization,
    'uptime': uptime,
  };
  
  factory Telemetry.fromJson(Map<String, dynamic> json) {
    return Telemetry(
      nodeId: json['nodeId'],
      timestamp: DateTime.parse(json['timestamp']),
      temperature: json['temperature']?.toDouble(),
      humidity: json['humidity']?.toDouble(),
      pressure: json['pressure']?.toDouble(),
      voltage: json['voltage']?.toDouble(),
      current: json['current']?.toDouble(),
      airUtilization: json['airUtilization'],
      channelUtilization: json['channelUtilization'],
      uptime: json['uptime']?.toDouble(),
    );
  }
}