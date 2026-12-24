enum HistoryEventType {
  created,
  updated,
  completed,
  reopened,
  deleted,
  arrivalTriggered,
  departureTriggered,
  simulatedAlert,
}

extension HistoryEventTypeX on HistoryEventType {
  String get label {
    switch (this) {
      case HistoryEventType.created:
        return 'Created';
      case HistoryEventType.updated:
        return 'Updated';
      case HistoryEventType.completed:
        return 'Completed';
      case HistoryEventType.reopened:
        return 'Reopened';
      case HistoryEventType.deleted:
        return 'Deleted';
      case HistoryEventType.arrivalTriggered:
        return 'Arrival Alert';
      case HistoryEventType.departureTriggered:
        return 'Departure Alert';
      case HistoryEventType.simulatedAlert:
        return 'Simulated Alert';
    }
  }

  bool get isGeofenceEvent =>
      this == HistoryEventType.arrivalTriggered ||
      this == HistoryEventType.departureTriggered ||
      this == HistoryEventType.simulatedAlert;
}

class ReminderHistoryItem {
  final String id;
  final String reminderId;
  final String reminderTitle;
  final String locationName;
  final HistoryEventType eventType;
  final String details;
  final DateTime timestamp;

  const ReminderHistoryItem({
    required this.id,
    required this.reminderId,
    required this.reminderTitle,
    required this.locationName,
    required this.eventType,
    required this.details,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reminderId': reminderId,
      'reminderTitle': reminderTitle,
      'locationName': locationName,
      'eventType': eventType.name,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ReminderHistoryItem.fromMap(Map<String, dynamic> map) {
    return ReminderHistoryItem(
      id: map['id'] as String,
      reminderId: map['reminderId'] as String? ?? '',
      reminderTitle: map['reminderTitle'] as String? ?? '',
      locationName: map['locationName'] as String? ?? '',
      eventType: HistoryEventType.values.firstWhere(
        (e) => e.name == map['eventType'],
        orElse: () => HistoryEventType.created,
      ),
      details: map['details'] as String? ?? '',
      timestamp:
          DateTime.tryParse(map['timestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
