import 'package:flutter_test/flutter_test.dart';
import 'package:remind_me_there/models/reminder.dart';

void main() {
  test('Reminder JSON round-trip preserves fields', () {
    final now = DateTime(2026, 12, 24, 14, 30);
    final original = Reminder(
      id: 'rem_1',
      title: 'Buy milk',
      description: '2 liters',
      scheduledAt: now,
      locationName: 'Grocery Store',
      latitude: 12.9352,
      longitude: 77.6245,
      radiusMeters: 200,
      type: ReminderType.arrival,
      priority: ReminderPriority.high,
      createdAt: now,
      updatedAt: now,
    );

    final decoded = Reminder.fromJson(original.toJson());
    expect(decoded.id, original.id);
    expect(decoded.title, original.title);
    expect(decoded.description, original.description);
    expect(decoded.locationName, original.locationName);
    expect(decoded.latitude, original.latitude);
    expect(decoded.longitude, original.longitude);
    expect(decoded.radiusMeters, 200);
    expect(decoded.type, ReminderType.arrival);
    expect(decoded.priority, ReminderPriority.high);
    expect(decoded.canMonitorGeofence, isTrue);
  });

  test('Time-only reminder cannot monitor geofence', () {
    final now = DateTime(2026, 12, 24, 14, 30);
    final r = Reminder(
      id: 'rem_2',
      title: 'Drink water',
      description: '',
      scheduledAt: now,
      locationName: '',
      type: ReminderType.timeOnly,
      createdAt: now,
      updatedAt: now,
    );
    expect(r.canMonitorGeofence, isFalse);
  });
}
