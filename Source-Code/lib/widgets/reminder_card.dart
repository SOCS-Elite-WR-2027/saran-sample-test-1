import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_formatter.dart';
import '../models/reminder.dart';

class ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback? onEdit;

  const ReminderCard({
    super.key,
    required this.reminder,
    required this.onTap,
    required this.onToggleComplete,
    this.onEdit,
  });

  Color _typeColor(ReminderType type, ColorScheme scheme) {
    switch (type) {
      case ReminderType.arrival:
        return AppTheme.arrivalGreen;
      case ReminderType.departure:
        return AppTheme.departureAmber;
      case ReminderType.timeAndLocation:
        return scheme.primary;
      case ReminderType.timeOnly:
        return scheme.secondary;
    }
  }

  IconData _typeIcon(ReminderType type) {
    switch (type) {
      case ReminderType.arrival:
        return Icons.login_rounded;
      case ReminderType.departure:
        return Icons.logout_rounded;
      case ReminderType.timeAndLocation:
        return Icons.pin_drop_rounded;
      case ReminderType.timeOnly:
        return Icons.schedule_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final badgeColor = _typeColor(reminder.type, scheme);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: InkWell(
                  onTap: onToggleComplete,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      reminder.isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: reminder.isCompleted
                          ? AppTheme.arrivalGreen
                          : scheme.primary,
                      size: 26,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            reminder.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              decoration: reminder.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: reminder.isCompleted
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                        if (onEdit != null)
                          IconButton(
                            onPressed: onEdit,
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            tooltip: 'Edit reminder',
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    if (reminder.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        reminder.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniChip(
                          icon: _typeIcon(reminder.type),
                          label: reminder.type.shortLabel,
                          color: badgeColor,
                        ),
                        if (reminder.locationName.isNotEmpty)
                          _MiniChip(
                            icon: Icons.place_outlined,
                            label: reminder.locationName,
                            color: scheme.primary,
                          ),
                        _MiniChip(
                          icon: Icons.access_time_rounded,
                          label:
                              '${DateFormatter.friendlyDateLabel(reminder.scheduledAt)}, ${DateFormatter.formatTime(reminder.scheduledAt)}',
                          color: scheme.onSurfaceVariant,
                        ),
                        if (reminder.type.usesLocation)
                          _MiniChip(
                            icon: Icons.radar_rounded,
                            label: '${reminder.radiusMeters.round()} m',
                            color: reminder.canMonitorGeofence
                                ? AppTheme.arrivalGreen
                                : scheme.onSurfaceVariant,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MiniChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
