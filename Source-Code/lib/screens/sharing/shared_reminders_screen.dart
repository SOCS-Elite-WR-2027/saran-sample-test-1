import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../state/app_controller.dart';
import '../../widgets/empty_state.dart';

class SharedRemindersScreen extends StatelessWidget {
  final AppController controller;

  const SharedRemindersScreen({super.key, required this.controller});

  Future<void> _showAddDemoDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final recipientCtrl = TextEditingController(text: 'Family Group (Demo)');
    String trigger = 'On Arrival';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Add Demo Shared Reminder'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Reminder title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'Location name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: recipientCtrl,
                  decoration: const InputDecoration(labelText: 'Share with (demo label)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: trigger,
                  decoration: const InputDecoration(labelText: 'Trigger type'),
                  items: const [
                    DropdownMenuItem(value: 'On Arrival', child: Text('On Arrival')),
                    DropdownMenuItem(value: 'On Departure', child: Text('On Departure')),
                  ],
                  onChanged: (v) {
                    if (v != null) setStateDialog(() => trigger = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty ||
                    locationCtrl.text.trim().isEmpty) {
                  return;
                }
                Navigator.of(ctx).pop(true);
              },
              child: const Text('Save Locally'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await controller.addDemoSharedReminder(
        title: titleCtrl.text.trim(),
        locationName: locationCtrl.text.trim(),
        sharedWith: recipientCtrl.text.trim(),
        triggerLabel: trigger,
      );
    }
    titleCtrl.dispose();
    locationCtrl.dispose();
    recipientCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = controller.sharedDemo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Reminders'),
        actions: [
          IconButton(
            tooltip: 'Add demo share',
            onPressed: () => _showAddDemoDialog(context),
            icon: const Icon(Icons.person_add_alt_1_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Clear, honest Demo Mode banner
          Card(
            color: AppTheme.departureAmber.withValues(alpha: 0.14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: AppTheme.departureAmber,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DEMO MODE — Local Only',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.departureAmber,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Firebase or another cloud backend is not configured yet. Shared reminders below are stored only on this device for previewing the feature — cross-device sharing is not active.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            EmptyState(
              icon: Icons.group_outlined,
              title: 'No demo shared reminders',
              message: 'Add a sample entry to preview the sharing screen locally.',
              actionLabel: 'Add Demo Share',
              onAction: () => _showAddDemoDialog(context),
            )
          else
            ...items.map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.departureAmber.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'DEMO',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.departureAmber,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete demo item',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () =>
                                controller.deleteDemoSharedReminder(item.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.locationName} • ${item.triggerLabel}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'From ${item.sharedBy} to ${item.sharedWith} • ${DateFormatter.relativeTime(item.updatedAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              controller.toggleDemoSharedAccepted(item.id),
                          icon: Icon(
                            item.accepted
                                ? Icons.check_circle_rounded
                                : Icons.pending_outlined,
                            size: 18,
                          ),
                          label: Text(
                            item.accepted ? 'Accepted (Demo)' : 'Pending — Accept',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
