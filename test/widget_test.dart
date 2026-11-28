import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roozaneh/data/task_storage.dart';
import 'package:roozaneh/main.dart';
import 'package:roozaneh/models/task.dart';
import 'package:roozaneh/widgets/task_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add, validate, complete, edit, delete, undo, and reload', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const RoozanehApp());
    await tester.pumpAndSettle();
    expect(find.text('هنوز کاری ثبت نشده'), findsOneWidget);

    await tester.tap(find.text('کار جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('افزودن کار'));
    await tester.pumpAndSettle();
    expect(find.text('لطفاً عنوان کار را وارد کنید.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'مطالعه');
    await tester.enterText(find.byType(TextFormField).last, 'فصل اول');
    await tester.tap(find.text('افزودن کار'));
    await tester.pumpAndSettle();
    expect(find.text('مطالعه'), findsOneWidget);
    expect(find.text('فصل اول'), findsOneWidget);
    expect(find.text('1 کار باقی‌مانده'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('0 کار باقی‌مانده'), findsOneWidget);
    final completed = tester.widget<Text>(find.text('مطالعه'));
    expect(completed.style?.decoration, TextDecoration.lineThrough);

    await tester.tap(find.byTooltip('ویرایش مطالعه'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'مطالعه Dart');
    await tester.enterText(find.byType(TextFormField).last, 'فصل دوم');
    await tester.tap(find.text('ذخیره تغییرات'));
    await tester.pumpAndSettle();
    expect(find.text('مطالعه Dart'), findsOneWidget);
    expect(find.text('فصل دوم'), findsOneWidget);
    expect(find.text('0 کار باقی‌مانده'), findsOneWidget);

    await tester.drag(
      find.ancestor(
        of: find.text('مطالعه Dart'),
        matching: find.byType(Dismissible),
      ),
      const Offset(500, 0),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('هنوز کاری ثبت نشده'), findsOneWidget);
    await tester.tap(find.text('بازگردانی'));
    await tester.pumpAndSettle();
    expect(find.text('مطالعه Dart'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const RoozanehApp());
    await tester.pumpAndSettle();
    expect(find.text('مطالعه Dart'), findsOneWidget);
    expect(find.text('فصل دوم'), findsOneWidget);
    expect(find.text('0 کار باقی‌مانده'), findsOneWidget);

    await tester.tap(find.byTooltip('حالت تاریک'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const RoozanehApp());
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('undo returns a task to its original position and saves it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final storage = TaskStorage(preferences);
    await storage.save(const [
      Task(id: '1', title: 'اول', description: ''),
      Task(id: '2', title: 'دوم', description: ''),
      Task(id: '3', title: 'سوم', description: ''),
    ]);
    await tester.pumpWidget(const RoozanehApp());
    await tester.pumpAndSettle();

    await tester.drag(
      find.ancestor(of: find.text('دوم'), matching: find.byType(Dismissible)),
      const Offset(500, 0),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 300));
    expect(storage.load().map((task) => task.title), ['اول', 'سوم']);

    await tester.tap(find.text('بازگردانی'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<TaskTile>(find.byType(TaskTile))
          .map((tile) => tile.task.title),
      ['اول', 'دوم', 'سوم'],
    );
    expect(storage.load().map((task) => task.title), ['اول', 'دوم', 'سوم']);
  });

  testWidgets('corrupt saved data never appears as an empty list', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(TaskStorage.tasksKey, 'broken json');
    await tester.pumpWidget(const RoozanehApp());
    await tester.pumpAndSettle();

    expect(find.text('داده‌ها بارگذاری نشد'), findsOneWidget);
    expect(find.text('هنوز کاری ثبت نشده'), findsNothing);
    expect(preferences.getString(TaskStorage.tasksKey), 'broken json');
  });
}
