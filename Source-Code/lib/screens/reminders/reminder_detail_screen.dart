import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/reminder.dart';
import '../../state/app_controller.dart';
import 'reminder_form_screen.dart';

class ReminderDetailScreen extends StatelessWidget {
  final AppController controller;
  final String reminderId;

  const ReminderDetailScreen({
    super.key,
    required this.controller,
    required this.reminderId,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final match = controller.reminders.where((r) => r.id == reminderId);
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Reminder Details')),
            body: const Center(child: Text('This reminder no longer exists.')),
          );
        }
        final reminder = match.first;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Reminder Details'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReminderFormScreen(
                      controller: controller,
                      existing: reminder,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete reminder?'),
                      content: Text('Delete "${reminder.title}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await controller.deleteReminder(reminder.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: (reminder.isCompleted
                                      ? AppTheme.arrivalGreen
                                      : scheme.primary)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              reminder.isCompleted
                                  ? 'Completed'
                                  : reminder.type.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: reminder.isCompleted
                                    ? AppTheme.arrivalGreen
                                    : scheme.primary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Priority: ${reminder.priority.label}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        reminder.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (reminder.description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          reminder.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.schedule_rounded),
                      title: const Text('Scheduled Time'),
                      subtitle:
                          Text(DateFormatter.formatDateTime(reminder.scheduledAt)),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.place_rounded),
                      title: const Text('Location'),
                      subtitle: Text(
                        reminder.locationName.isEmpty
                            ? 'No location attached'
                            : reminder.locationName,
                      ),
                    ),
                    if (reminder.hasCoordinates) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.gps_fixed_rounded),
                        title: const Text('Coordinates'),
                        subtitle: Text(
                          '${reminder.latitude!.toStringAsFixed(5)}, ${reminder.longitude!.toStringAsFixed(5)}',
                        ),
                      ),
                    ],
                    if (reminder.type.usesLocation) ...[
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.radar_rounded),
                        title: const Text('Geofence Monitoring'),
                        subtitle: Text(
                          'Radius: ${reminder.radiusMeters.round()} m',
                        ),
                        value: reminder.isGeofenceActive && !reminder.isCompleted,
                        onChanged: reminder.isCompleted
                            ? null
                            : (_) => controller.toggleGeofenceActive(reminder.id),
                      ),
                    ],
                  ],
                ),
              ),
              if (reminder.type.usesLocation) ...[
                const SizedBox(height: 14),
                Card(
                  color: scheme.secondaryContainer.withValues(alpha: 0.45),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.science_outlined, color: scheme.secondary),
                            const SizedBox(width: 8),
                            Text(
                              'Local Alert Simulation (Testing Only)',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Use these buttons to test notification & history behavior locally. Real GPS geofencing must be tested on a physical Android device.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await controller.simulateGeofenceEvent(
                                    reminder,
                                    isArrival: true,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Simulated arrival event logged.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.login_rounded, size: 18),
                                label: const Text('Test Arrival'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await controller.simulateGeofenceEvent(
                                    reminder,
                                    isArrival: false,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Simulated departure event logged.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.logout_rounded, size: 18),
                                label: const Text('Test Departure'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => controller.toggleReminderCompleted(reminder.id),
                icon: Icon(
                  reminder.isCompleted
                      ? Icons.replay_rounded
                      : Icons.check_circle_outline_rounded,
                ),
                label: Text(
                  reminder.isCompleted
                      ? 'Reopen Reminder'
                      : 'Mark as Completed',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
