/// Local-only demo model representing a shared reminder.
/// Firebase / cloud sync is NOT configured in this project.
class SharedReminderDemo {
  final String id;
  final String title;
  final String locationName;
  final String sharedWith;
  final String sharedBy;
  final String triggerLabel;
  final bool accepted;
  final DateTime updatedAt;

  const SharedReminderDemo({
    required this.id,
    required this.title,
    required this.locationName,
    required this.sharedWith,
    required this.sharedBy,
    required this.triggerLabel,
    this.accepted = true,
    required this.updatedAt,
  });

  SharedReminderDemo copyWith({
    bool? accepted,
    DateTime? updatedAt,
  }) {
    return SharedReminderDemo(
      id: id,
      title: title,
      locationName: locationName,
      sharedWith: sharedWith,
      sharedBy: sharedBy,
      triggerLabel: triggerLabel,
      accepted: accepted ?? this.accepted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'locationName': locationName,
      'sharedWith': sharedWith,
      'sharedBy': sharedBy,
      'triggerLabel': triggerLabel,
      'accepted': accepted,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SharedReminderDemo.fromMap(Map<String, dynamic> map) {
    return SharedReminderDemo(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      locationName: map['locationName'] as String? ?? '',
      sharedWith: map['sharedWith'] as String? ?? '',
      sharedBy: map['sharedBy'] as String? ?? '',
      triggerLabel: map['triggerLabel'] as String? ?? 'On Arrival',
      accepted: map['accepted'] as bool? ?? true,
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
