import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

class TaskStorage {
  const TaskStorage(this.preferences);

  static const tasksKey = 'tasks_v1';
  final SharedPreferences preferences;

  List<Task> load() {
    final raw = preferences.getString(tasksKey);
    if (raw == null) return [];
    // Parse every item before returning. A corrupt value is left untouched so
    // the user can retry or recover it instead of losing the saved list.
    final decoded = jsonDecode(raw);
    if (decoded is! List) throw const FormatException('Invalid task list');
    final tasks = decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid task item');
      }
      return Task.fromJson(item);
    }).toList();
    if (tasks.map((task) => task.id).toSet().length != tasks.length) {
      throw const FormatException('Duplicate task IDs');
    }
    return tasks;
  }

  Future<void> save(List<Task> tasks) async {
    final raw = jsonEncode(tasks.map((task) => task.toJson()).toList());
    final saved = await preferences.setString(tasksKey, raw);
    if (!saved) throw StateError('Tasks could not be saved');
  }
}
