import 'dart:convert';

enum ReminderType {
  arrival,
  departure,
  timeAndLocation,
  timeOnly,
}

extension ReminderTypeX on ReminderType {
  String get label {
    switch (this) {
      case ReminderType.arrival:
        return 'Arrival';
      case ReminderType.departure:
        return 'Departure';
      case ReminderType.timeAndLocation:
        return 'Time + Location';
      case ReminderType.timeOnly:
        return 'Time Only';
    }
  }

  String get shortLabel {
    switch (this) {
      case ReminderType.arrival:
        return 'On Arrival';
      case ReminderType.departure:
        return 'On Departure';
      case ReminderType.timeAndLocation:
        return 'Time & Place';
      case ReminderType.timeOnly:
        return 'Scheduled';
    }
  }

  bool get usesLocation => this != ReminderType.timeOnly;

  bool get triggersOnArrival =>
      this == ReminderType.arrival || this == ReminderType.timeAndLocation;

  bool get triggersOnDeparture =>
      this == ReminderType.departure || this == ReminderType.timeAndLocation;
}

enum ReminderPriority { low, medium, high }

extension ReminderPriorityX on ReminderPriority {
  String get label {
    switch (this) {
      case ReminderPriority.low:
        return 'Low';
      case ReminderPriority.medium:
        return 'Medium';
      case ReminderPriority.high:
        return 'High';
    }
  }
}

class Reminder {
  final String id;
  final String title;
  final String description;
  final DateTime scheduledAt;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final double radiusMeters;
  final ReminderType type;
  final ReminderPriority priority;
  final bool isCompleted;
  final bool isGeofenceActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  const Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledAt,
    required this.locationName,
    this.latitude,
    this.longitude,
    this.radiusMeters = 150.0,
    required this.type,
    this.priority = ReminderPriority.medium,
    this.isCompleted = false,
    this.isGeofenceActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  bool get canMonitorGeofence =>
      !isCompleted && isGeofenceActive && type.usesLocation && hasCoordinates;

  Reminder copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? scheduledAt,
    String? locationName,
    double? latitude,
    double? longitude,
    bool clearCoordinates = false,
    double? radiusMeters,
    ReminderType? type,
    ReminderPriority? priority,
    bool? isCompleted,
    bool? isGeofenceActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      locationName: locationName ?? this.locationName,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
      radiusMeters: radiusMeters ?? this.radiusMeters,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      isGeofenceActive: isGeofenceActive ?? this.isGeofenceActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'scheduledAt': scheduledAt.toIso8601String(),
      'locationName': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'type': type.name,
      'priority': priority.name,
      'isCompleted': isCompleted,
      'isGeofenceActive': isGeofenceActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      scheduledAt: DateTime.tryParse(map['scheduledAt'] as String? ?? '') ??
          DateTime.now(),
      locationName: map['locationName'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      radiusMeters: (map['radiusMeters'] as num?)?.toDouble() ?? 150.0,
      type: ReminderType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ReminderType.arrival,
      ),
      priority: ReminderPriority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => ReminderPriority.medium,
      ),
      isCompleted: map['isCompleted'] as bool? ?? false,
      isGeofenceActive: map['isGeofenceActive'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
      completedAt: map['completedAt'] != null
          ? DateTime.tryParse(map['completedAt'] as String)
          : null,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Reminder.fromJson(String source) =>
      Reminder.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
