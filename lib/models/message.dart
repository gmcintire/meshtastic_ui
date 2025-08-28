class Message {
  final String id;
  final String text;
  final String fromId;
  final String? fromName;
  final String? toId;
  final String? toName;
  final DateTime timestamp;
  final MessageType type;
  final bool isIncoming;
  final bool isAcknowledged;
  final int? hopLimit;
  final int? rssi;
  final double? snr;
  
  Message({
    required this.id,
    required this.text,
    required this.fromId,
    this.fromName,
    this.toId,
    this.toName,
    required this.timestamp,
    this.type = MessageType.direct,
    this.isIncoming = false,
    this.isAcknowledged = false,
    this.hopLimit,
    this.rssi,
    this.snr,
  });
  
  Message copyWith({
    String? id,
    String? text,
    String? fromId,
    String? fromName,
    String? toId,
    String? toName,
    DateTime? timestamp,
    MessageType? type,
    bool? isIncoming,
    bool? isAcknowledged,
    int? hopLimit,
    int? rssi,
    double? snr,
  }) {
    return Message(
      id: id ?? this.id,
      text: text ?? this.text,
      fromId: fromId ?? this.fromId,
      fromName: fromName ?? this.fromName,
      toId: toId ?? this.toId,
      toName: toName ?? this.toName,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isIncoming: isIncoming ?? this.isIncoming,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
      hopLimit: hopLimit ?? this.hopLimit,
      rssi: rssi ?? this.rssi,
      snr: snr ?? this.snr,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'fromId': fromId,
    'fromName': fromName,
    'toId': toId,
    'toName': toName,
    'timestamp': timestamp.toIso8601String(),
    'type': type.index,
    'isIncoming': isIncoming,
    'isAcknowledged': isAcknowledged,
    'hopLimit': hopLimit,
    'rssi': rssi,
    'snr': snr,
  };
  
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      text: json['text'],
      fromId: json['fromId'],
      fromName: json['fromName'],
      toId: json['toId'],
      toName: json['toName'],
      timestamp: DateTime.parse(json['timestamp']),
      type: MessageType.values[json['type'] ?? 0],
      isIncoming: json['isIncoming'] ?? false,
      isAcknowledged: json['isAcknowledged'] ?? false,
      hopLimit: json['hopLimit'],
      rssi: json['rssi'],
      snr: json['snr']?.toDouble(),
    );
  }
}

enum MessageType {
  direct,
  broadcast,
  group,
  position,
  telemetry,
  nodeInfo,
  routing
}