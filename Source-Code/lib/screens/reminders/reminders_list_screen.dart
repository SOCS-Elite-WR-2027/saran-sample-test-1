import 'package:material_ui/material_ui.dart';

import '../../models/reminder.dart';
import '../../state/app_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/reminder_card.dart';
import 'reminder_detail_screen.dart';
import 'reminder_form_screen.dart';

enum _ReminderFilter { all, active, arrival, departure, completed }

class RemindersListScreen extends StatefulWidget {
  final AppController controller;
  final VoidCallback onAddReminder;

  const RemindersListScreen({
    super.key,
    required this.controller,
    required this.onAddReminder,
  });

  @override
  State<RemindersListScreen> createState() => _RemindersListScreenState();
}

class _RemindersListScreenState extends State<RemindersListScreen> {
  final TextEditingController _searchController = TextEditingController();
  _ReminderFilter _filter = _ReminderFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Reminder> _filtered() {
    final query = _searchController.text.trim().toLowerCase();
    return widget.controller.reminders.where((r) {
      final matchesFilter = switch (_filter) {
        _ReminderFilter.all => true,
        _ReminderFilter.active => !r.isCompleted,
        _ReminderFilter.arrival =>
          r.type == ReminderType.arrival || r.type == ReminderType.timeAndLocation,
        _ReminderFilter.departure =>
          r.type == ReminderType.departure ||
              r.type == ReminderType.timeAndLocation,
        _ReminderFilter.completed => r.isCompleted,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.description.toLowerCase().contains(query) ||
          r.locationName.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return a.scheduledAt.compareTo(b.scheduledAt);
      });
  }

  Future<void> _confirmDelete(Reminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete reminder?'),
        content: Text('Remove "${reminder.title}" permanently?'),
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
    if (confirmed == true) {
      await widget.controller.deleteReminder(reminder.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reminders'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search reminders or places...',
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
                _chip(_ReminderFilter.all, 'All'),
                _chip(_ReminderFilter.active, 'Active'),
                _chip(_ReminderFilter.arrival, 'Arrival'),
                _chip(_ReminderFilter.departure, 'Departure'),
                _chip(_ReminderFilter.completed, 'Completed'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'No reminders match',
                    message:
                        'Try changing your filter or create a new reminder.',
                    actionLabel: 'Add Reminder',
                    onAction: widget.onAddReminder,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final r = items[index];
                      return Dismissible(
                        key: ValueKey(r.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) async {
                          await _confirmDelete(r);
                          return false;
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        child: ReminderCard(
                          reminder: r,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReminderDetailScreen(
                                controller: widget.controller,
                                reminderId: r.id,
                              ),
                            ),
                          ),
                          onToggleComplete: () =>
                              widget.controller.toggleReminderCompleted(r.id),
                          onEdit: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReminderFormScreen(
                                controller: widget.controller,
                                existing: r,
                              ),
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

  Widget _chip(_ReminderFilter value, String label) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }
}
