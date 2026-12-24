import 'package:flutter_test/flutter_test.dart';
import 'package:remind_me_there/core/utils/distance_utils.dart';
import 'package:remind_me_there/models/reminder.dart';
import 'package:remind_me_there/services/geofence_service.dart';
import 'package:remind_me_there/services/location_service.dart';

void main() {
  group('DistanceUtils', () {
    test('returns 0 for identical coordinates', () {
      final d = DistanceUtils.haversineMeters(
        lat1: 12.9716,
        lon1: 77.5946,
        lat2: 12.9716,
        lon2: 77.5946,
      );
      expect(d, closeTo(0, 0.01));
    });

    test('computes approximate distance for ~111m latitude shift', () {
      final d = DistanceUtils.haversineMeters(
        lat1: 12.9716,
        lon1: 77.5946,
        lat2: 12.9726,
        lon2: 77.5946,
      );
      expect(d, closeTo(111.2, 2.0));
    });
  });

  group('GeofenceService.evaluatePosition', () {
    late GeofenceService service;

    setUp(() {
      service = GeofenceService(LocationService());
    });

    Reminder makeReminder(ReminderType type, {double radius = 150}) {
      final now = DateTime(2026, 12, 24, 10, 0);
      return Reminder(
        id: 'r1',
        title: 'Test Place',
        description: '',
        scheduledAt: now,
        locationName: 'Office',
        latitude: 12.9716,
        longitude: 77.5946,
        radiusMeters: radius,
        type: type,
        createdAt: now,
        updatedAt: now,
      );
    }

    test('emits arrival event on outside -> inside transition', () {
      final reminder = makeReminder(ReminderType.arrival, radius: 150);

      // Initial reading outside (no event emitted on first sample)
      final first = service.evaluatePosition(
        latitude: 12.9800,
        longitude: 77.5946,
        reminders: [reminder],
      );
      expect(first, isEmpty);

      // Second reading inside
      final second = service.evaluatePosition(
        latitude: 12.9716,
        longitude: 77.5946,
        reminders: [reminder],
      );
      expect(second.length, 1);
      expect(second.first.transition, GeofenceTransition.arrival);
    });

    test('emits departure event on inside -> outside transition', () {
      final reminder = makeReminder(ReminderType.departure, radius: 150);
      service.seedState(reminder.id, isInside: true);

      final events = service.evaluatePosition(
        latitude: 12.9800,
        longitude: 77.5946,
        reminders: [reminder],
      );
      expect(events.length, 1);
      expect(events.first.transition, GeofenceTransition.departure);
    });

    test('ignores completed reminders', () {
      final reminder = makeReminder(ReminderType.arrival).copyWith(
        isCompleted: true,
      );
      service.seedState(reminder.id, isInside: false);

      final events = service.evaluatePosition(
        latitude: 12.9716,
        longitude: 77.5946,
        reminders: [reminder],
      );
      expect(events, isEmpty);
    });
  });
}
