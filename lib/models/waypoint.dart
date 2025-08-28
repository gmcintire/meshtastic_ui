import 'package:latlong2/latlong.dart';

class Waypoint {
  final String id;
  final String name;
  final String? description;
  final LatLng position;
  final DateTime createdAt;
  final WaypointIcon icon;
  final String? notes;
  bool isLocked;
  
  Waypoint({
    required this.id,
    required this.name,
    this.description,
    required this.position,
    required this.createdAt,
    this.icon = WaypointIcon.pin,
    this.notes,
    this.isLocked = false,
  });
  
  Waypoint copyWith({
    String? id,
    String? name,
    String? description,
    LatLng? position,
    DateTime? createdAt,
    WaypointIcon? icon,
    String? notes,
    bool? isLocked,
  }) {
    return Waypoint(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
      icon: icon ?? this.icon,
      notes: notes ?? this.notes,
      isLocked: isLocked ?? this.isLocked,
    );
  }
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'latitude': position.latitude,
    'longitude': position.longitude,
    'createdAt': createdAt.toIso8601String(),
    'icon': icon.index,
    'notes': notes,
    'isLocked': isLocked,
  };
  
  factory Waypoint.fromJson(Map<String, dynamic> json) {
    return Waypoint(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      position: LatLng(json['latitude'], json['longitude']),
      createdAt: DateTime.parse(json['createdAt']),
      icon: WaypointIcon.values[json['icon'] ?? 0],
      notes: json['notes'],
      isLocked: json['isLocked'] ?? false,
    );
  }
}

enum WaypointIcon {
  pin,
  flag,
  home,
  work,
  star,
  heart,
  warning,
  info,
  camping,
  parking,
  food,
  water,
  shelter,
  medical,
  danger,
  summit,
}