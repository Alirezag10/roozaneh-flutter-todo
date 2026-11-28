import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/task_storage.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.preferences,
    required this.isDark,
    required this.onToggleTheme,
  });

  final SharedPreferences preferences;
  final bool isDark;
  final Future<bool> Function() onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TaskStorage _storage;
  List<Task> _tasks = [];
  Future<void> _pendingSave = Future.value();
  bool _loading = true;
  bool _loadFailed = false;

  int get _remaining => _tasks.where((task) => !task.isCompleted).length;

  @override
  void initState() {
    super.initState();
    _storage = TaskStorage(widget.preferences);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = _storage.load();
      if (!mounted) return;
      setState(() {
        _tasks = tasks;
        _loading = false;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  void _saveTasks() {
    // Capture this state now and serialize writes in user-action order.
    final snapshot = List<Task>.of(_tasks);
    _pendingSave = _pendingSave.then((_) => _storage.save(snapshot)).catchError(
      (Object _) {
        if (mounted) _message('ذخیره کارها انجام نشد. دوباره تلاش کنید.');
      },
    );
  }

  void _message(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _openForm({Task? task}) async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => AddTaskScreen(task: task)),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (task == null) {
        _tasks = [..._tasks, result];
      } else {
        _tasks = [
          for (final current in _tasks)
            if (current.id == task.id) result else current,
        ];
      }
    });
    _saveTasks();
    _message(task == null ? 'کار جدید اضافه شد.' : 'تغییرات ذخیره شد.');
  }

  void _toggleCompleted(Task task, bool? completed) {
    if (completed == null) return;
    setState(() {
      _tasks = [
        for (final current in _tasks)
          if (current.id == task.id)
            current.copyWith(isCompleted: completed)
          else
            current,
      ];
    });
    _saveTasks();
  }

  void _delete(Task task) {
    final index = _tasks.indexWhere((current) => current.id == task.id);
    if (index < 0) return;
    setState(() => _tasks = [..._tasks]..removeAt(index));
    _saveTasks();
    // Undo must be available immediately, even after earlier success messages.
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..removeCurrentSnackBar();
    _message(
      '«${task.title}» حذف شد.',
      action: SnackBarAction(
        label: 'بازگردانی',
        onPressed: () {
          if (_tasks.any((current) => current.id == task.id)) return;
          setState(() {
            final restored = [..._tasks];
            restored.insert(index.clamp(0, restored.length), task);
            _tasks = restored;
          });
          _saveTasks();
        },
      ),
    );
  }

  Future<void> _changeTheme() async {
    final saved = await widget.onToggleTheme();
    if (!saved && mounted) _message('ذخیره حالت نمایش انجام نشد.');
  }

  Widget _emptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.task_alt_rounded, size: 68, color: colors.primary),
            const SizedBox(height: 20),
            Text(
              'هنوز کاری ثبت نشده',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'با دکمه پایین، اولین کارت را اضافه کن.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('روزانه', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(
              _loading
                  ? 'در حال بارگذاری...'
                  : _loadFailed
                  ? 'داده‌ها بارگذاری نشد'
                  : '$_remaining کار باقی‌مانده',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'حالت روشن' : 'حالت تاریک',
            onPressed: _changeTheme,
            icon: Icon(
              widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadFailed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'خواندن کارهای ذخیره‌شده ممکن نشد. اطلاعات قبلی دست‌نخورده باقی مانده است.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        setState(() => _loading = true);
                        _loadTasks();
                      },
                      child: const Text('تلاش دوباره'),
                    ),
                  ],
                ),
              ),
            )
          : _tasks.isEmpty
          ? _emptyState(context)
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.horizontal,
                        background: _dismissBackground(context, true),
                        secondaryBackground: _dismissBackground(context, false),
                        onDismissed: (_) => _delete(task),
                        child: TaskTile(
                          task: task,
                          onChanged: (value) => _toggleCompleted(task, value),
                          onEdit: () => _openForm(task: task),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
      floatingActionButton: _loading || _loadFailed
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('کار جدید'),
            ),
    );
  }

  Widget _dismissBackground(BuildContext context, bool start) {
    return Container(
      alignment: start ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.delete_outline_rounded,
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    );
  }
}
