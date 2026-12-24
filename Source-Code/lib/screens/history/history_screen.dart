import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/reminder_history_item.dart';
import '../../state/app_controller.dart';
import '../../widgets/empty_state.dart';

enum _HistoryFilter { all, completed, geofence, edits }

class HistoryScreen extends StatefulWidget {
  final AppController controller;

  const HistoryScreen({super.key, required this.controller});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  _HistoryFilter _filter = _HistoryFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ReminderHistoryItem> _filtered() {
    final query = _searchController.text.trim().toLowerCase();
    return widget.controller.history.where((item) {
      final matchesFilter = switch (_filter) {
        _HistoryFilter.all => true,
        _HistoryFilter.completed => item.eventType == HistoryEventType.completed,
        _HistoryFilter.geofence => item.eventType.isGeofenceEvent,
        _HistoryFilter.edits =>
          item.eventType == HistoryEventType.created ||
              item.eventType == HistoryEventType.updated ||
              item.eventType == HistoryEventType.reopened ||
              item.eventType == HistoryEventType.deleted,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return item.reminderTitle.toLowerCase().contains(query) ||
          item.locationName.toLowerCase().contains(query) ||
          item.details.toLowerCase().contains(query);
    }).toList();
  }

  IconData _iconFor(HistoryEventType type) {
    switch (type) {
      case HistoryEventType.created:
        return Icons.add_circle_outline_rounded;
      case HistoryEventType.updated:
        return Icons.edit_outlined;
      case HistoryEventType.completed:
        return Icons.check_circle_rounded;
      case HistoryEventType.reopened:
        return Icons.replay_rounded;
      case HistoryEventType.deleted:
        return Icons.delete_outline_rounded;
      case HistoryEventType.arrivalTriggered:
        return Icons.login_rounded;
      case HistoryEventType.departureTriggered:
        return Icons.logout_rounded;
      case HistoryEventType.simulatedAlert:
        return Icons.science_outlined;
    }
  }

  Color _colorFor(HistoryEventType type, ColorScheme scheme) {
    switch (type) {
      case HistoryEventType.completed:
      case HistoryEventType.arrivalTriggered:
        return AppTheme.arrivalGreen;
      case HistoryEventType.departureTriggered:
        return AppTheme.departureAmber;
      case HistoryEventType.deleted:
        return scheme.error;
      case HistoryEventType.simulatedAlert:
        return scheme.secondary;
      default:
        return scheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = _filtered();

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (widget.controller.history.isNotEmpty)
            IconButton(
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear history?'),
                    content: const Text(
                      'This removes the local activity log. Your active reminders stay intact.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                );
                if (ok == true) await widget.controller.clearHistory();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search activity log...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip(_HistoryFilter.all, 'All'),
                _chip(_HistoryFilter.completed, 'Completed'),
                _chip(_HistoryFilter.geofence, 'Alerts'),
                _chip(_HistoryFilter.edits, 'Activity'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.history_toggle_off_rounded,
                    title: 'No history entries yet',
                    message:
                        'Adding, completing, or triggering reminders will appear here.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final color = _colorFor(item.eventType, scheme);
                      return Card(
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_iconFor(item.eventType), color: color, size: 20),
                          ),
                          title: Text(
                            item.reminderTitle,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.eventType.label} • ${DateFormatter.relativeTime(item.timestamp)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(item.details),
                                if (item.locationName.isNotEmpty)
                                  Text(
                                    'Place: ${item.locationName}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(_HistoryFilter value, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == value,
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }
}
