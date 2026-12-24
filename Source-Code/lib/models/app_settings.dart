import 'package:material_ui/material_ui.dart';

class AppSettings {
  final String profileName;
  final String profileEmail;
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool arrivalAlertsEnabled;
  final bool departureAlertsEnabled;
  final bool soundEnabled;
  final bool geofenceMonitoringEnabled;
  final double defaultRadiusMeters;

  const AppSettings({
    this.profileName = 'Saran',
    this.profileEmail = 'local-user@remindmethere.app',
    this.themeMode = ThemeMode.system,
    this.notificationsEnabled = true,
    this.arrivalAlertsEnabled = true,
    this.departureAlertsEnabled = true,
    this.soundEnabled = true,
    this.geofenceMonitoringEnabled = true,
    this.defaultRadiusMeters = 150.0,
  });

  AppSettings copyWith({
    String? profileName,
    String? profileEmail,
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    bool? arrivalAlertsEnabled,
    bool? departureAlertsEnabled,
    bool? soundEnabled,
    bool? geofenceMonitoringEnabled,
    double? defaultRadiusMeters,
  }) {
    return AppSettings(
      profileName: profileName ?? this.profileName,
      profileEmail: profileEmail ?? this.profileEmail,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      arrivalAlertsEnabled: arrivalAlertsEnabled ?? this.arrivalAlertsEnabled,
      departureAlertsEnabled:
          departureAlertsEnabled ?? this.departureAlertsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      geofenceMonitoringEnabled:
          geofenceMonitoringEnabled ?? this.geofenceMonitoringEnabled,
      defaultRadiusMeters: defaultRadiusMeters ?? this.defaultRadiusMeters,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'profileName': profileName,
      'profileEmail': profileEmail,
      'themeMode': themeMode.name,
      'notificationsEnabled': notificationsEnabled,
      'arrivalAlertsEnabled': arrivalAlertsEnabled,
      'departureAlertsEnabled': departureAlertsEnabled,
      'soundEnabled': soundEnabled,
      'geofenceMonitoringEnabled': geofenceMonitoringEnabled,
      'defaultRadiusMeters': defaultRadiusMeters,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      profileName: map['profileName'] as String? ?? 'Saran',
      profileEmail:
          map['profileEmail'] as String? ?? 'local-user@remindmethere.app',
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == map['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      arrivalAlertsEnabled: map['arrivalAlertsEnabled'] as bool? ?? true,
      departureAlertsEnabled: map['departureAlertsEnabled'] as bool? ?? true,
      soundEnabled: map['soundEnabled'] as bool? ?? true,
      geofenceMonitoringEnabled:
          map['geofenceMonitoringEnabled'] as bool? ?? true,
      defaultRadiusMeters:
          (map['defaultRadiusMeters'] as num?)?.toDouble() ?? 150.0,
    );
  }
}
