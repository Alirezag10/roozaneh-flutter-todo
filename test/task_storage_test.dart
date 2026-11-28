import 'package:flutter_test/flutter_test.dart';
import 'package:roozaneh/data/task_storage.dart';
import 'package:roozaneh/models/task.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'tasks keep their IDs, text, and completion state after storage',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final storage = TaskStorage(preferences);
      const task = Task(
        id: 'stable-id',
        title: 'تمرین',
        description: 'فصل سوم',
        isCompleted: true,
      );

      await storage.save([task]);
      final restored = storage.load().single;

      expect(restored.toJson(), task.toJson());
    },
  );

  test('invalid saved data is not overwritten', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(TaskStorage.tasksKey, 'broken json');
    final storage = TaskStorage(preferences);

    expect(storage.load, throwsFormatException);
    expect(preferences.getString(TaskStorage.tasksKey), 'broken json');
  });
}
