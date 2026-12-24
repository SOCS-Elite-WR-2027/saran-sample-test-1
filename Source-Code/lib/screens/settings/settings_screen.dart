import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../state/app_controller.dart';

class SettingsScreen extends StatelessWidget {
  final AppController controller;

  const SettingsScreen({super.key, required this.controller});

  Future<void> _editProfile(BuildContext context) async {
    final nameCtrl = TextEditingController(text: controller.settings.profileName);
    final emailCtrl = TextEditingController(text: controller.settings.profileEmail);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Local Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Display name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email (stored locally)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await controller.updateSettings(
        controller.settings.copyWith(
          profileName: nameCtrl.text.trim(),
          profileEmail: emailCtrl.text.trim(),
        ),
      );
    }
    nameCtrl.dispose();
    emailCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = controller.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // Profile card
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: scheme.primary.withValues(alpha: 0.14),
                child: Icon(Icons.person_rounded, color: scheme.primary),
              ),
              title: Text(
                s.profileName.isEmpty ? 'Local User' : s.profileName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${s.profileEmail}\nOffline profile (no login required)'),
              isThreeLine: true,
              trailing: IconButton(
                onPressed: () => _editProfile(context),
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit profile',
              ),
            ),
          ),
          const SizedBox(height: 18),

          _SectionLabel('Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'App Theme',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_rounded, size: 16),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_rounded, size: 16),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_rounded, size: 16),
                      ),
                    ],
                    selected: {s.themeMode},
                    onSelectionChanged: (modes) {
                      controller.updateSettings(
                        s.copyWith(themeMode: modes.first),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          _SectionLabel('Notifications'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Enable Notifications'),
                  subtitle: const Text('Master switch for reminder alerts'),
                  value: s.notificationsEnabled,
                  onChanged: (v) => controller.updateSettings(
                    s.copyWith(notificationsEnabled: v),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.login_rounded),
                  title: const Text('Arrival Alerts'),
                  value: s.arrivalAlertsEnabled,
                  onChanged: s.notificationsEnabled
                      ? (v) => controller.updateSettings(
                            s.copyWith(arrivalAlertsEnabled: v),
                          )
                      : null,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.logout_rounded),
                  title: const Text('Departure Alerts'),
                  value: s.departureAlertsEnabled,
                  onChanged: s.notificationsEnabled
                      ? (v) => controller.updateSettings(
                            s.copyWith(departureAlertsEnabled: v),
                          )
                      : null,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: const Text('Sound & Vibration'),
                  value: s.soundEnabled,
                  onChanged: s.notificationsEnabled
                      ? (v) =>
                          controller.updateSettings(s.copyWith(soundEnabled: v))
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.send_to_mobile_rounded),
                  title: const Text('Send Test Notification'),
                  subtitle: Text(
                    controller.notificationPermissionGranted
                        ? 'Permission granted'
                        : 'Permission not granted yet',
                  ),
                  trailing: TextButton(
                    onPressed: () async {
                      final ok = await controller.sendTestNotification();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Test notification requested.'
                                  : 'Notification could not be shown (check Android permission).',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text('Test'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          _SectionLabel('Location & Geofencing'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.radar_rounded),
                  title: const Text('Geofence Monitoring'),
                  subtitle: Text(
                    controller.isMonitoringGeofences
                        ? 'Active (${controller.activeGeofenceCount} reminders)'
                        : 'Paused / awaiting permission',
                  ),
                  value: s.geofenceMonitoringEnabled,
                  onChanged: (v) => controller.updateSettings(
                    s.copyWith(geofenceMonitoringEnabled: v),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Default Geofence Radius',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          Text(
                            '${s.defaultRadiusMeters.round()} m',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        min: AppConstants.minGeofenceRadiusMeters,
                        max: AppConstants.maxGeofenceRadiusMeters,
                        divisions: 19,
                        value: s.defaultRadiusMeters.clamp(
                          AppConstants.minGeofenceRadiusMeters,
                          AppConstants.maxGeofenceRadiusMeters,
                        ),
                        onChanged: (v) => controller.updateSettings(
                          s.copyWith(defaultRadiusMeters: v),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: controller.locationAccess.canReadLocation
                        ? AppTheme.arrivalGreen
                        : AppTheme.departureAmber,
                  ),
                  title: const Text('Location Permission Status'),
                  subtitle: Text(controller.locationAccess.message),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final res = await controller.requestLocationPermissions(
                            includeBackground: true,
                          );
                          await controller.requestNotificationPermission();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(res.message)),
                            );
                          }
                        },
                        icon: const Icon(Icons.security_rounded, size: 18),
                        label: const Text('Grant Permissions'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            controller.locationService.openDeviceAppSettings(),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: const Text('App Settings'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          _SectionLabel('About'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text(AppConstants.appName),
              subtitle: const Text(
                'Version ${AppConstants.appVersion} • Local-first Flutter app.\n'
                'Maps: OpenStreetMap (no API key needed).\n'
                'Sharing: Demo Mode (no backend configured).',
              ),
              isThreeLine: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
