import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../core/utils/distance_utils.dart';
import '../models/reminder.dart';
import 'location_service.dart';

enum GeofenceTransition { arrival, departure }

class GeofenceEvent {
  final Reminder reminder;
  final GeofenceTransition transition;
  final double distanceMeters;
  final DateTime timestamp;

  const GeofenceEvent({
    required this.reminder,
    required this.transition,
    required this.distanceMeters,
    required this.timestamp,
  });
}

class GeofenceService {
  final LocationService _locationService;
  StreamSubscription<Position>? _subscription;
  final Map<String, bool> _wasInside = {};
  bool _isRunning = false;

  GeofenceService(this._locationService);

  bool get isRunning => _isRunning;

  /// Pure evaluation helper so transition logic can be unit-tested cleanly.
  List<GeofenceEvent> evaluatePosition({
    required double latitude,
    required double longitude,
    required List<Reminder> reminders,
    DateTime? now,
  }) {
    final events = <GeofenceEvent>[];
    final activeIds = <String>{};
    final timestamp = now ?? DateTime.now();

    for (final reminder in reminders) {
      if (!reminder.canMonitorGeofence) continue;
      activeIds.add(reminder.id);

      final distance = DistanceUtils.haversineMeters(
        lat1: latitude,
        lon1: longitude,
        lat2: reminder.latitude!,
        lon2: reminder.longitude!,
      );
      final isInside = distance <= reminder.radiusMeters;
      final previous = _wasInside[reminder.id];
      _wasInside[reminder.id] = isInside;

      // Only emit on an actual boundary transition once initial state is known.
      if (previous == null) continue;

      if (!previous && isInside && reminder.type.triggersOnArrival) {
        events.add(
          GeofenceEvent(
            reminder: reminder,
            transition: GeofenceTransition.arrival,
            distanceMeters: distance,
            timestamp: timestamp,
          ),
        );
      } else if (previous && !isInside && reminder.type.triggersOnDeparture) {
        events.add(
          GeofenceEvent(
            reminder: reminder,
            transition: GeofenceTransition.departure,
            distanceMeters: distance,
            timestamp: timestamp,
          ),
        );
      }
    }

    _wasInside.removeWhere((id, _) => !activeIds.contains(id));
    return events;
  }

  void seedState(String reminderId, {required bool isInside}) {
    _wasInside[reminderId] = isInside;
  }

  void resetState() {
    _wasInside.clear();
  }

  Future<bool> startMonitoring({
    required List<Reminder> Function() remindersProvider,
    required void Function(Position position) onPosition,
    required void Function(GeofenceEvent event) onEvent,
    required void Function(Object error) onError,
  }) async {
    await stopMonitoring();
    final access = await _locationService.checkStatus();
    if (!access.canReadLocation) {
      return false;
    }

    _isRunning = true;
    _subscription = _locationService.positionStream().listen(
      (position) {
        onPosition(position);
        final events = evaluatePosition(
          latitude: position.latitude,
          longitude: position.longitude,
          reminders: remindersProvider(),
        );
        for (final event in events) {
          onEvent(event);
        }
      },
      onError: onError,
      cancelOnError: false,
    );
    return true;
  }

  Future<void> stopMonitoring() async {
    await _subscription?.cancel();
    _subscription = null;
    _isRunning = false;
  }
}
