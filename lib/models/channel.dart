class Channel {
  final int index;
  final String name;
  final ChannelRole role;
  final String? psk;
  final int? uplinkEnabled;
  final int? downlinkEnabled;
  
  Channel({
    required this.index,
    required this.name,
    this.role = ChannelRole.disabled,
    this.psk,
    this.uplinkEnabled,
    this.downlinkEnabled,
  });
  
  Channel copyWith({
    int? index,
    String? name,
    ChannelRole? role,
    String? psk,
    int? uplinkEnabled,
    int? downlinkEnabled,
  }) {
    return Channel(
      index: index ?? this.index,
      name: name ?? this.name,
      role: role ?? this.role,
      psk: psk ?? this.psk,
      uplinkEnabled: uplinkEnabled ?? this.uplinkEnabled,
      downlinkEnabled: downlinkEnabled ?? this.downlinkEnabled,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'index': index,
    'name': name,
    'role': role.index,
    'psk': psk,
    'uplinkEnabled': uplinkEnabled,
    'downlinkEnabled': downlinkEnabled,
  };
  
  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      index: json['index'],
      name: json['name'],
      role: ChannelRole.values[json['role'] ?? 0],
      psk: json['psk'],
      uplinkEnabled: json['uplinkEnabled'],
      downlinkEnabled: json['downlinkEnabled'],
    );
  }
}

enum ChannelRole {
  disabled,
  primary,
  secondary
}