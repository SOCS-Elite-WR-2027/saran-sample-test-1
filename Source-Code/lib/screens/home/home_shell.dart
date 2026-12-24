import 'package:material_ui/material_ui.dart';

import '../../state/app_controller.dart';
import '../history/history_screen.dart';
import '../reminders/reminder_form_screen.dart';
import '../reminders/reminders_list_screen.dart';
import '../settings/settings_screen.dart';
import '../sharing/shared_reminders_screen.dart';
import 'dashboard_screen.dart';

class HomeShell extends StatefulWidget {
  final AppController controller;

  const HomeShell({super.key, required this.controller});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _selectTab(int newIndex) {
    setState(() => _index = newIndex);
  }

  Future<void> _openAddReminder() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReminderFormScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        controller: widget.controller,
        onNavigateTab: _selectTab,
        onAddReminder: _openAddReminder,
      ),
      RemindersListScreen(
        controller: widget.controller,
        onAddReminder: _openAddReminder,
      ),
      HistoryScreen(controller: widget.controller),
      SharedRemindersScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: _index == 0 || _index == 1
          ? FloatingActionButton.extended(
              onPressed: _openAddReminder,
              icon: const Icon(Icons.add_location_alt_rounded),
              label: const Text('Add Reminder'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Reminders',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group_rounded),
            label: 'Shared',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
