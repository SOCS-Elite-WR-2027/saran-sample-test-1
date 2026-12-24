class AppConstants {
  AppConstants._();

  static const String appName = 'RemindMeThere';
  static const String appTagline = 'Smart reminders right where you need them';
  static const String appVersion = '1.0.0';

  // Geofence defaults
  static const double defaultGeofenceRadiusMeters = 150.0;
  static const double minGeofenceRadiusMeters = 50.0;
  static const double maxGeofenceRadiusMeters = 1000.0;

  // Notification channel details
  static const String notificationChannelId = 'remind_me_there_geofence';
  static const String notificationChannelName = 'Location & Reminder Alerts';
  static const String notificationChannelDescription =
      'Notifications for arrival, departure, and scheduled reminders.';

  // Default fallback map center (Bengaluru, India) when GPS is unavailable
  static const double defaultLatitude = 12.9716;
  static const double defaultLongitude = 77.5946;

  // SharedPreferences keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyReminders = 'reminders_v1';
  static const String keyHistory = 'history_v1';
  static const String keySharedDemo = 'shared_demo_v1';
  static const String keySettings = 'settings_v1';
}
