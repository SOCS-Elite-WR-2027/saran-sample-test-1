import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/preset_locations.dart';
import '../core/utils/date_formatter.dart';
import '../models/app_settings.dart';
import '../models/reminder.dart';
import '../models/reminder_history_item.dart';
import '../models/shared_reminder_demo.dart';
import '../services/geofence_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class AppController extends ChangeNotifier {
  final StorageService storage;
  final LocationService locationService;
  final NotificationService notificationService;
  late final GeofenceService geofenceService;

  bool isInitialized = false;
  bool onboardingComplete = false;
  List<Reminder> reminders = [];
  List<ReminderHistoryItem> history = [];
  List<SharedReminderDemo> sharedDemo = [];
  AppSettings settings = const AppSettings();

  LocationAccessResult locationAccess = const LocationAccessResult(
    state: LocationAccessState.denied,
    message: 'Checking location permissions...',
  );
  bool notificationPermissionGranted = false;
  Position? lastKnownPosition;
  String geofenceStatusNote = 'Not started yet.';
  int _idCounter = 0;

  AppController({
    StorageService? storage,
    LocationService? locationService,
    NotificationService? notificationService,
  })  : storage = storage ?? StorageService(),
        locationService = locationService ?? LocationService(),
        notificationService = notificationService ?? NotificationService() {
    geofenceService = GeofenceService(this.locationService);
  }

  bool get isMonitoringGeofences => geofenceService.isRunning;

  List<Reminder> get activeReminders =>
      reminders.where((r) => !r.isCompleted).toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

  List<Reminder> get todayReminders => activeReminders
      .where((r) => DateFormatter.isToday(r.scheduledAt))
      .toList();

  List<Reminder> get upcomingReminders => activeReminders
      .where((r) =>
          !DateFormatter.isToday(r.scheduledAt) &&
          r.scheduledAt.isAfter(DateTime.now()))
      .toList();

  List<Reminder> get completedReminders =>
      reminders.where((r) => r.isCompleted).toList()
        ..sort((a, b) => (b.completedAt ?? b.updatedAt)
            .compareTo(a.completedAt ?? a.updatedAt));

  int get activeGeofenceCount =>
      reminders.where((r) => r.canMonitorGeofence).length;

  String _nextId(String prefix) {
    _idCounter += 1;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  Future<void> init({bool seedDefaults = true}) async {
    if (isInitialized) return;

    onboardingComplete = await storage.isOnboardingComplete();
    settings = await storage.loadSettings();
    reminders = await storage.loadReminders();
    history = await storage.loadHistory();
    sharedDemo = await storage.loadSharedDemo();

    if (seedDefaults && !onboardingComplete && reminders.isEmpty) {
      _seedSampleData();
      await storage.saveReminders(reminders);
      await storage.saveHistory(history);
      await storage.saveSharedDemo(sharedDemo);
    }

    await notificationService.initialize();
    await refreshPermissions();

    if (settings.geofenceMonitoringEnabled &&
        locationAccess.canReadLocation) {
      await startGeofenceMonitoring();
    } else if (!locationAccess.canReadLocation) {
      geofenceStatusNote = locationAccess.message;
    }

    isInitialized = true;
    notifyListeners();
  }

  void _seedSampleData() {
    final now = DateTime.now();
    final grocery = PresetLocations.items[3];
    final home = PresetLocations.items[0];
    final office = PresetLocations.items[1];
    final pharmacy = PresetLocations.items[4];

    reminders = [
      Reminder(
        id: 'sample_grocery',
        title: 'Buy milk and fresh vegetables',
        description: 'Check for organic tomatoes and whole wheat bread.',
        scheduledAt: now.add(const Duration(hours: 2)),
        locationName: grocery.name,
        latitude: grocery.latitude,
        longitude: grocery.longitude,
        radiusMeters: 150,
        type: ReminderType.arrival,
        priority: ReminderPriority.high,
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      Reminder(
        id: 'sample_keys',
        title: 'Take laptop charger & ID badge',
        description: 'Before heading out to campus or office.',
        scheduledAt: now.add(const Duration(hours: 4)),
        locationName: home.name,
        latitude: home.latitude,
        longitude: home.longitude,
        radiusMeters: 120,
        type: ReminderType.departure,
        priority: ReminderPriority.medium,
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
      Reminder(
        id: 'sample_submit',
        title: 'Submit sprint progress notes',
        description: 'Share notes with team when arriving tomorrow morning.',
        scheduledAt: now.add(const Duration(days: 1, hours: 1)),
        locationName: office.name,
        latitude: office.latitude,
        longitude: office.longitude,
        radiusMeters: 200,
        type: ReminderType.timeAndLocation,
        priority: ReminderPriority.medium,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Reminder(
        id: 'sample_pharmacy',
        title: 'Pick up prescription refills',
        description: 'Already collected earlier this week.',
        scheduledAt: now.subtract(const Duration(days: 1)),
        locationName: pharmacy.name,
        latitude: pharmacy.latitude,
        longitude: pharmacy.longitude,
        radiusMeters: 150,
        type: ReminderType.arrival,
        priority: ReminderPriority.low,
        isCompleted: true,
        isGeofenceActive: false,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
        completedAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    history = [
      ReminderHistoryItem(
        id: 'hist_sample_1',
        reminderId: 'sample_pharmacy',
        reminderTitle: 'Pick up prescription refills',
        locationName: pharmacy.name,
        eventType: HistoryEventType.completed,
        details: 'Sample completed reminder for initial preview.',
        timestamp: now.subtract(const Duration(days: 1)),
      ),
      ReminderHistoryItem(
        id: 'hist_sample_2',
        reminderId: 'sample_grocery',
        reminderTitle: 'Buy milk and fresh vegetables',
        locationName: grocery.name,
        eventType: HistoryEventType.created,
        details: 'Sample arrival reminder (150 m radius).',
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
    ];

    sharedDemo = [
      SharedReminderDemo(
        id: 'shared_demo_1',
        title: 'Pick up birthday cake',
        locationName: 'City Bakery (Demo)',
        sharedWith: 'Family Group (Demo)',
        sharedBy: 'You',
        triggerLabel: 'On Arrival',
        accepted: true,
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      SharedReminderDemo(
        id: 'shared_demo_2',
        title: 'Bring lab notebook to campus',
        locationName: 'College Campus (Demo)',
        sharedWith: 'Study Team (Demo)',
        sharedBy: 'Priya (Sample)',
        triggerLabel: 'On Departure',
        accepted: false,
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  Future<void> completeOnboarding() async {
    onboardingComplete = true;
    await storage.setOnboardingComplete(true);
    notifyListeners();
  }

  Future<void> refreshPermissions() async {
    locationAccess = await locationService.checkStatus();
    notificationPermissionGranted =
        await notificationService.isPermissionGranted();
    notifyListeners();
  }

  Future<LocationAccessResult> requestLocationPermissions({
    bool includeBackground = true,
  }) async {
    locationAccess = await locationService.requestLocationPermissions(
      includeBackground: includeBackground,
    );
    if (locationAccess.canReadLocation && settings.geofenceMonitoringEnabled) {
      await startGeofenceMonitoring();
    } else {
      geofenceStatusNote = locationAccess.message;
    }
    notifyListeners();
    return locationAccess;
  }

  Future<bool> requestNotificationPermission() async {
    notificationPermissionGranted =
        await notificationService.requestPermission();
    notifyListeners();
    return notificationPermissionGranted;
  }

  Future<bool> startGeofenceMonitoring() async {
    final started = await geofenceService.startMonitoring(
      remindersProvider: () => reminders,
      onPosition: (position) {
        lastKnownPosition = position;
        geofenceStatusNote =
            'Monitoring $activeGeofenceCount active geofence(s) in foreground.';
        notifyListeners();
      },
      onEvent: (event) async {
        await _handleGeofenceEvent(event);
      },
      onError: (error) {
        geofenceStatusNote = 'Location stream error: $error';
        notifyListeners();
      },
    );

    if (started) {
      geofenceStatusNote =
          'Monitoring $activeGeofenceCount active geofence(s). Background alerts while closed need physical device verification.';
    } else {
      geofenceStatusNote = locationAccess.message;
    }
    notifyListeners();
    return started;
  }

  Future<void> stopGeofenceMonitoring() async {
    await geofenceService.stopMonitoring();
    geofenceStatusNote = 'Geofence monitoring paused.';
    notifyListeners();
  }

  Future<void> _handleGeofenceEvent(GeofenceEvent event) async {
    final isArrival = event.transition == GeofenceTransition.arrival;
    final allowedBySettings = settings.notificationsEnabled &&
        (isArrival
            ? settings.arrivalAlertsEnabled
            : settings.departureAlertsEnabled);

    if (allowedBySettings) {
      await notificationService.showGeofenceAlert(
        reminderTitle: event.reminder.title,
        locationName: event.reminder.locationName.isEmpty
            ? 'selected location'
            : event.reminder.locationName,
        isArrival: isArrival,
        playSound: settings.soundEnabled,
      );
    }

    await _logHistory(
      reminderId: event.reminder.id,
      reminderTitle: event.reminder.title,
      locationName: event.reminder.locationName,
      eventType: isArrival
          ? HistoryEventType.arrivalTriggered
          : HistoryEventType.departureTriggered,
      details:
          '${isArrival ? 'Entered' : 'Exited'} ${event.reminder.radiusMeters.round()} m geofence (distance: ${event.distanceMeters.round()} m).',
    );
  }

  /// Clearly labeled local test simulation (does not claim real GPS movement).
  Future<bool> simulateGeofenceEvent(
    Reminder reminder, {
    required bool isArrival,
  }) async {
    final label = isArrival ? 'Arrival' : 'Departure';
    var notified = false;

    if (settings.notificationsEnabled) {
      notified = await notificationService.showGeofenceAlert(
        reminderTitle: reminder.title,
        locationName: reminder.locationName.isEmpty
            ? 'selected location'
            : reminder.locationName,
        isArrival: isArrival,
        simulated: true,
        playSound: settings.soundEnabled,
      );
    }

    await _logHistory(
      reminderId: reminder.id,
      reminderTitle: reminder.title,
      locationName: reminder.locationName,
      eventType: HistoryEventType.simulatedAlert,
      details:
          'Local $label simulation (not a real GPS event). Notification sent: ${notified ? 'yes' : 'no'}.',
    );
    return notified;
  }

  Future<bool> sendTestNotification() {
    return notificationService.showTestNotification(
      playSound: settings.soundEnabled,
    );
  }

  Future<Reminder> addReminder({
    required String title,
    required String description,
    required DateTime scheduledAt,
    required String locationName,
    double? latitude,
    double? longitude,
    required double radiusMeters,
    required ReminderType type,
    required ReminderPriority priority,
    bool isGeofenceActive = true,
  }) async {
    final now = DateTime.now();
    final reminder = Reminder(
      id: _nextId('rem'),
      title: title.trim(),
      description: description.trim(),
      scheduledAt: scheduledAt,
      locationName: locationName.trim(),
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
      type: type,
      priority: priority,
      isGeofenceActive: type.usesLocation && isGeofenceActive,
      createdAt: now,
      updatedAt: now,
    );

    reminders = [reminder, ...reminders];
    await storage.saveReminders(reminders);
    await _logHistory(
      reminderId: reminder.id,
      reminderTitle: reminder.title,
      locationName: reminder.locationName,
      eventType: HistoryEventType.created,
      details: type.usesLocation
          ? '${type.label} alert (${radiusMeters.round()} m radius).'
          : 'Time-only scheduled reminder.',
    );
    notifyListeners();
    return reminder;
  }

  Future<void> updateReminder(Reminder updated) async {
    final index = reminders.indexWhere((r) => r.id == updated.id);
    if (index == -1) return;

    final next = updated.copyWith(updatedAt: DateTime.now());
    reminders = [...reminders]..[index] = next;
    await storage.saveReminders(reminders);
    await _logHistory(
      reminderId: next.id,
      reminderTitle: next.title,
      locationName: next.locationName,
      eventType: HistoryEventType.updated,
      details: 'Reminder details updated (${next.type.label}).',
    );
    notifyListeners();
  }

  Future<void> deleteReminder(String id) async {
    final index = reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final removed = reminders[index];
    reminders = reminders.where((r) => r.id != id).toList();
    await storage.saveReminders(reminders);
    await _logHistory(
      reminderId: removed.id,
      reminderTitle: removed.title,
      locationName: removed.locationName,
      eventType: HistoryEventType.deleted,
      details: 'Reminder deleted.',
    );
    notifyListeners();
  }

  Future<void> toggleReminderCompleted(String id) async {
    final index = reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final current = reminders[index];
    final nextCompleted = !current.isCompleted;
    final updated = current.copyWith(
      isCompleted: nextCompleted,
      isGeofenceActive: nextCompleted ? false : current.type.usesLocation,
      completedAt: nextCompleted ? DateTime.now() : null,
      clearCompletedAt: !nextCompleted,
      updatedAt: DateTime.now(),
    );

    reminders = [...reminders]..[index] = updated;
    await storage.saveReminders(reminders);
    await _logHistory(
      reminderId: updated.id,
      reminderTitle: updated.title,
      locationName: updated.locationName,
      eventType: nextCompleted
          ? HistoryEventType.completed
          : HistoryEventType.reopened,
      details: nextCompleted
          ? 'Marked as completed.'
          : 'Reopened and returned to active list.',
    );
    notifyListeners();
  }

  Future<void> toggleGeofenceActive(String id) async {
    final index = reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final current = reminders[index];
    if (!current.type.usesLocation || current.isCompleted) return;
    final updated = current.copyWith(
      isGeofenceActive: !current.isGeofenceActive,
      updatedAt: DateTime.now(),
    );
    reminders = [...reminders]..[index] = updated;
    await storage.saveReminders(reminders);
    notifyListeners();
  }

  Future<void> _logHistory({
    required String reminderId,
    required String reminderTitle,
    required String locationName,
    required HistoryEventType eventType,
    required String details,
  }) async {
    final entry = ReminderHistoryItem(
      id: _nextId('hist'),
      reminderId: reminderId,
      reminderTitle: reminderTitle,
      locationName: locationName,
      eventType: eventType,
      details: details,
      timestamp: DateTime.now(),
    );
    history = [entry, ...history];
    if (history.length > 200) {
      history = history.sublist(0, 200);
    }
    await storage.saveHistory(history);
  }

  Future<void> clearHistory() async {
    history = [];
    await storage.saveHistory(history);
    notifyListeners();
  }

  Future<void> addDemoSharedReminder({
    required String title,
    required String locationName,
    required String sharedWith,
    required String triggerLabel,
  }) async {
    final item = SharedReminderDemo(
      id: _nextId('shared'),
      title: title.trim(),
      locationName: locationName.trim(),
      sharedWith: sharedWith.trim(),
      sharedBy: settings.profileName.isEmpty ? 'You' : settings.profileName,
      triggerLabel: triggerLabel,
      accepted: true,
      updatedAt: DateTime.now(),
    );
    sharedDemo = [item, ...sharedDemo];
    await storage.saveSharedDemo(sharedDemo);
    notifyListeners();
  }

  Future<void> toggleDemoSharedAccepted(String id) async {
    final index = sharedDemo.indexWhere((s) => s.id == id);
    if (index == -1) return;
    final item = sharedDemo[index];
    sharedDemo = [...sharedDemo]
      ..[index] = item.copyWith(
        accepted: !item.accepted,
        updatedAt: DateTime.now(),
      );
    await storage.saveSharedDemo(sharedDemo);
    notifyListeners();
  }

  Future<void> deleteDemoSharedReminder(String id) async {
    sharedDemo = sharedDemo.where((s) => s.id != id).toList();
    await storage.saveSharedDemo(sharedDemo);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    final monitoringChanged =
        next.geofenceMonitoringEnabled != settings.geofenceMonitoringEnabled;
    settings = next;
    await storage.saveSettings(settings);

    if (monitoringChanged) {
      if (next.geofenceMonitoringEnabled) {
        await startGeofenceMonitoring();
      } else {
        await stopGeofenceMonitoring();
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    geofenceService.stopMonitoring();
    super.dispose();
  }
}
