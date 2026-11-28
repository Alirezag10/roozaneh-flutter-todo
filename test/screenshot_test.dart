import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roozaneh/data/task_storage.dart';
import 'package:roozaneh/main.dart';
import 'package:roozaneh/models/task.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture real Flutter renders in both themes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final persian = FontLoader('Vazirmatn')
      ..addFont(rootBundle.load('assets/fonts/Vazirmatn.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([persian.load(), icons.load()]);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await TaskStorage(preferences).save(const [
      Task(
        id: 'demo-1',
        title: 'مرور درس برنامه‌نویسی',
        description: 'فصل ویجت‌ها و مدیریت وضعیت',
      ),
      Task(
        id: 'demo-2',
        title: 'تحویل پروژه دانشگاه',
        description: 'بررسی نهایی و آماده‌سازی README',
      ),
      Task(
        id: 'demo-3',
        title: 'پیاده‌روی عصر',
        description: 'نیم ساعت استراحت بعد از درس',
        isCompleted: true,
      ),
    ]);

    await tester.pumpWidget(const RoozanehApp());
    await tester.pumpAndSettle();
    expect(find.text('مرور درس برنامه‌نویسی'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/home-light.png'),
    );

    await tester.tap(find.byTooltip('حالت تاریک'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('حالت روشن'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/home-dark.png'),
    );
  });
}
