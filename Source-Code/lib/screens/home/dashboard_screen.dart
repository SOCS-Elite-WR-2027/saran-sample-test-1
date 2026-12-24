import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../models/reminder.dart';
import '../../state/app_controller.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/reminder_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_tile.dart';
import '../reminders/reminder_detail_screen.dart';
import '../reminders/reminder_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AppController controller;
  final void Function(int tabIndex) onNavigateTab;
  final VoidCallback onAddReminder;

  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
    required this.onAddReminder,
  });

  void _openDetail(BuildContext context, Reminder reminder) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReminderDetailScreen(
          controller: controller,
          reminderId: reminder.id,
        ),
      ),
    );
  }

  void _openEdit(BuildContext context, Reminder reminder) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReminderFormScreen(
          controller: controller,
          existing: reminder,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = controller.todayReminders;
    final upcoming = controller.upcomingReminders;
    final completed = controller.completedReminders;
    final displayName = controller.settings.profileName.trim().isEmpty
        ? 'there'
        : controller.settings.profileName.trim();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshPermissions,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
            children: [
              // Header
              Row(
                children: [
                  const AppLogo(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $displayName',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'RemindMeThere • ${controller.activeGeofenceCount} active geofence(s)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => onNavigateTab(4),
                    icon: const Icon(Icons.settings_outlined),
                    tooltip: 'Settings',
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Geofence status banner
              Card(
                color: controller.isMonitoringGeofences
                    ? AppTheme.primaryTeal.withValues(alpha: 0.1)
                    : scheme.secondaryContainer.withValues(alpha: 0.55),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        controller.isMonitoringGeofences
                            ? Icons.radar_rounded
                            : Icons.location_searching_rounded,
                        color: controller.isMonitoringGeofences
                            ? AppTheme.primaryTeal
                            : scheme.secondary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.isMonitoringGeofences
                                  ? 'Geofence monitoring active'
                                  : 'Location monitoring standby',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.geofenceStatusNote,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      TextButton(
                        onPressed: () => onNavigateTab(4),
                        child: const Text('Setup'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Stats row
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Today',
                      value: '${today.length}',
                      icon: Icons.today_rounded,
                      color: AppTheme.primaryTeal,
                      onTap: () => onNavigateTab(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      label: 'Upcoming',
                      value: '${upcoming.length}',
                      icon: Icons.upcoming_rounded,
                      color: AppTheme.departureAmber,
                      onTap: () => onNavigateTab(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      label: 'Completed',
                      value: '${completed.length}',
                      icon: Icons.task_alt_rounded,
                      color: AppTheme.arrivalGreen,
                      onTap: () => onNavigateTab(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Quick Actions
              const SectionHeader(title: 'Quick Actions'),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.35,
                children: [
                  _QuickActionButton(
                    icon: Icons.add_location_alt_rounded,
                    label: 'Add Reminder',
                    color: AppTheme.primaryTeal,
                    onTap: onAddReminder,
                  ),
                  _QuickActionButton(
                    icon: Icons.checklist_rounded,
                    label: 'My Reminders',
                    color: AppTheme.accentCoral,
                    onTap: () => onNavigateTab(1),
                  ),
                  _QuickActionButton(
                    icon: Icons.history_rounded,
                    label: 'History',
                    color: const Color(0xFF4F46E5),
                    onTap: () => onNavigateTab(2),
                  ),
                  _QuickActionButton(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    color: const Color(0xFF475569),
                    onTap: () => onNavigateTab(4),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Today's reminders
              SectionHeader(
                title: "Today's Reminders",
                actionLabel: 'See all',
                onAction: () => onNavigateTab(1),
              ),
              const SizedBox(height: 8),
              if (today.isEmpty)
                EmptyState(
                  icon: Icons.event_available_rounded,
                  title: 'Nothing due today',
                  message: 'Create a reminder pinned to a place you visit today.',
                  actionLabel: 'Add Reminder',
                  onAction: onAddReminder,
                )
              else
                ...today.take(3).map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ReminderCard(
                          reminder: r,
                          onTap: () => _openDetail(context, r),
                          onToggleComplete: () =>
                              controller.toggleReminderCompleted(r.id),
                          onEdit: () => _openEdit(context, r),
                        ),
                      ),
                    ),

              const SizedBox(height: 16),

              // Upcoming reminders
              SectionHeader(
                title: 'Upcoming Reminders',
                actionLabel: 'Manage',
                onAction: () => onNavigateTab(1),
              ),
              const SizedBox(height: 8),
              if (upcoming.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No upcoming reminders scheduled after today.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...upcoming.take(3).map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ReminderCard(
                          reminder: r,
                          onTap: () => _openDetail(context, r),
                          onToggleComplete: () =>
                              controller.toggleReminderCompleted(r.id),
                          onEdit: () => _openEdit(context, r),
                        ),
                      ),
                    ),

              const SizedBox(height: 16),

              // Completed reminders
              SectionHeader(
                title: 'Completed Reminders',
                actionLabel: 'History',
                onAction: () => onNavigateTab(2),
              ),
              const SizedBox(height: 8),
              if (completed.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Completed reminders will show up here.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...completed.take(2).map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ReminderCard(
                          reminder: r,
                          onTap: () => _openDetail(context, r),
                          onToggleComplete: () =>
                              controller.toggleReminderCompleted(r.id),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
