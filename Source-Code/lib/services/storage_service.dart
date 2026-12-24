import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/app_settings.dart';
import '../models/reminder.dart';
import '../models/reminder_history_item.dart';
import '../models/shared_reminder_demo.dart';

class StorageService {
  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<bool> isOnboardingComplete() async {
    final prefs = await _instance();
    return prefs.getBool(AppConstants.keyOnboardingComplete) ?? false;
  }

  Future<void> setOnboardingComplete(bool value) async {
    final prefs = await _instance();
    await prefs.setBool(AppConstants.keyOnboardingComplete, value);
  }

  Future<List<Reminder>> loadReminders() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.keyReminders);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Reminder.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveReminders(List<Reminder> reminders) async {
    final prefs = await _instance();
    final encoded = jsonEncode(reminders.map((r) => r.toMap()).toList());
    await prefs.setString(AppConstants.keyReminders, encoded);
  }

  Future<List<ReminderHistoryItem>> loadHistory() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.keyHistory);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ReminderHistoryItem.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<ReminderHistoryItem> items) async {
    final prefs = await _instance();
    final encoded = jsonEncode(items.map((e) => e.toMap()).toList());
    await prefs.setString(AppConstants.keyHistory, encoded);
  }

  Future<List<SharedReminderDemo>> loadSharedDemo() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.keySharedDemo);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => SharedReminderDemo.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSharedDemo(List<SharedReminderDemo> items) async {
    final prefs = await _instance();
    final encoded = jsonEncode(items.map((e) => e.toMap()).toList());
    await prefs.setString(AppConstants.keySharedDemo, encoded);
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.keySettings);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings.fromMap(map);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _instance();
    await prefs.setString(
      AppConstants.keySettings,
      jsonEncode(settings.toMap()),
    );
  }
}
