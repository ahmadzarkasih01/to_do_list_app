import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/empty_state.dart';
import 'add_task_page.dart';
import '../widgets/task_list_tile.dart';
import '../widgets/header_summary.dart';

/// StatefulWidget: Halaman Utama (Task List) - berisi logic state utama untuk daftar tugas
class HomePage extends StatefulWidget {
  final List<Task> initialTasks;
  final bool isDarkMode;
  final VoidCallback onToggleDarkMode;

  const HomePage({
    Key? key,
    required this.initialTasks,
    required this.isDarkMode,
    required this.onToggleDarkMode,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

/// State HomePage: menyimpan list tugas, sorting, dan interaksi UI
class _HomePageState extends State<HomePage> {
  late List<Task> _tasks;
  SortOption _sortOption = SortOption.byStatusThenName;

  Task? _recentlyDeletedTask;
  int? _recentlyDeletedIndex;

  @override
  void initState() {
    super.initState();
    // clone initial tasks to local state (in-memory)
    _tasks = widget.initialTasks.map((t) => t.copyWith()).toList();
    //_tasks = [];
    //_loadTasks();
    _applySort();
  }

  // Future<void> _loadTasks() async {
  //   final prefs = await SharedPreferences.getInstance();
  //
  //   final stored = prefs.getString('tasks');
  //
  //   if (stored != null) {
  //     final data = jsonDecode(stored) as List;
  //     _tasks = data.map((e) => Task.fromJson(e)).toList();
  //   } else {
  //     // clone initial tasks only jika belum ada di local storage
  //     _tasks = widget.initialTasks.map((t) => t.copyWith()).toList();
  //   }
  //
  //   _applySort();
  // }

  void _applySort() {
    setState(() {
      if (_sortOption == SortOption.byName) {
        _tasks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      } else if (_sortOption == SortOption.byStatus) {
        // completed last
        _tasks.sort((a, b) => a.completed == b.completed ? a.title.compareTo(b.title) : (a.completed ? 1 : -1));
      } else if (_sortOption == SortOption.byStatusThenName) {
        // incomplete first, then name
        _tasks.sort((a, b) {
          if (a.completed == b.completed) {
            return a.title.toLowerCase().compareTo(b.title.toLowerCase());
          }
          return a.completed ? 1 : -1;
        });
      }
    });
  }

  void _toggleTaskCompleted(String id) {
    setState(() {
      final idx = _tasks.indexWhere((t) => t.id == id);
      if (idx != -1) {
        _tasks[idx].completed = !_tasks[idx].completed;
        _applySort();
      }
    });
    //_saveTasks();
  }

  // void _removeTask(String id) {
  //   setState(() {
  //     _tasks.removeWhere((t) => t.id == id);
  //   });
  // }

  void _removeTaskWithUndo(BuildContext context, String id, int index) {
    setState(() {
      _recentlyDeletedTask = _tasks[index];
      _recentlyDeletedIndex = index;
      _tasks.removeAt(index);
    });
    //_saveTasks();

    // Pastikan snackBar tampil SETELAH rebuild selesai
    //WidgetsBinding.instance.addPostFrameCallback((_) {
    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tugas "${_recentlyDeletedTask?.title}" dihapus'),
        duration: const Duration(seconds: 5), // <-- Sekarang bekerja
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (_recentlyDeletedTask != null && _recentlyDeletedIndex != null) {
              setState(() {
                final insertIndex = _recentlyDeletedIndex!.clamp(0, _tasks.length);
                _tasks.insert(insertIndex, _recentlyDeletedTask!);
                _recentlyDeletedTask = null;
                _recentlyDeletedIndex = null;
              });
              //_saveTasks();
            }
          },
        ),
      ),
    );
    //});
  }

  // Future<void> _saveTasks() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final jsonList = _tasks.map((t) => t.toJson()).toList();
  //   prefs.setString('tasks', jsonEncode(jsonList));
  // }

  Future<void> _openAddTaskPage() async {
    // Hero animation + custom page transition
    final newTask = await Navigator.of(context).push<Task>(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => FadeTransition(
          opacity: animation,
          child: AddTaskPage(),
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final offsetAnim = Tween<Offset>(begin: const Offset(0.0, 0.2), end: Offset.zero).animate(animation);
          return SlideTransition(position: offsetAnim, child: FadeTransition(opacity: animation, child: child));
        },
      ),
    );

    if (newTask != null) {
      setState(() {
        _tasks.add(newTask);
        _applySort();
      });
    }
    //_saveTasks();
  }

  // Build sorting menu
  List<PopupMenuEntry<SortOption>> _buildSortMenu() {
    return [
      CheckedPopupMenuItem(
        value: SortOption.byStatusThenName,
        checked: _sortOption == SortOption.byStatusThenName,
        child: const Text('Status → Nama (default)'),
      ),
      CheckedPopupMenuItem(
        value: SortOption.byStatus,
        checked: _sortOption == SortOption.byStatus,
        child: const Text('Status'),
      ),
      CheckedPopupMenuItem(
        value: SortOption.byName,
        checked: _sortOption == SortOption.byName,
        child: const Text('Nama (A→Z)'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Responsive sizing helpers
    final mq = MediaQuery.of(context);
    final isLandscape = mq.orientation == Orientation.landscape;
    final bodyPadding = EdgeInsets.symmetric(horizontal: isLandscape ? 24.0 : 16.0, vertical: 12.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modern To-Do List'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
            icon: Icon(widget.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: widget.onToggleDarkMode,
          ),
          PopupMenuButton<SortOption>(
            onSelected: (opt) {
              setState(() => _sortOption = opt);
              _applySort();
            },
            itemBuilder: (context) => _buildSortMenu(),
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: bodyPadding,
          child: Column(
            children: [
              // Search / info row (kept minimal)
              HeaderSummary(total: _tasks.length, completed: _tasks.where((t) => t.completed).length),
              const SizedBox(height: 12),
              Expanded(
                child: _tasks.isEmpty ? const EmptyState() : _buildTaskList(context),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Hero(
        tag: 'addTaskFab',
        child: FloatingActionButton.extended(
          heroTag: null,
          onPressed: _openAddTaskPage,
          icon: const Icon(Icons.add),
          label: const Text('Tambah'),
        ),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: _tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final task = _tasks[index];
        return Dismissible(
          key: Key(task.id),
          background: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.centerLeft,
            color: Colors.redAccent,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          secondaryBackground: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.centerRight,
            color: Colors.redAccent,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            // optional: you can show confirm dialog here. We'll allow immediate dismiss.
            _removeTaskWithUndo(context, task.id, index);
            return false;
          },
          // onDismissed: (direction) {
          //   // use our undo-aware removal
          //
          // },
          // direction: DismissDirection.horizontal,
          // onDismissed: (_) => _removeTask(task.id),
          child: TaskListTile(
            // StatelessWidget component for each task item
            task: task,
            onTap: () => _toggleTaskCompleted(task.id),
            onLongPress: () => _showTaskDetails(context, task),
          ),
        );
      },
    );
  }

  void _showTaskDetails(BuildContext context, Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            top: 16,
            left: 16,
            right: 16,
          ),
          child: Wrap(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(task.title, style: Theme.of(context).textTheme.headlineSmall),
                subtitle: Text(task.description),
                trailing: Icon(task.completed ? Icons.check_circle : Icons.circle_outlined),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _toggleTaskCompleted(task.id);
                    },
                    icon: const Icon(Icons.check),
                    label: Text(task.completed ? 'Mark as Undone' : 'Mark as Done'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      final idx = _tasks.indexWhere((t) => t.id == task.id);
                      if (idx != -1) _removeTaskWithUndo(context, task.id, idx);
                    },
                    child: const Text('Hapus'),
                  ),
                  // OutlinedButton(
                  //   onPressed: () {
                  //     Navigator.of(context).pop();
                  //     _removeTask(task.id);
                  //   },
                  //   child: const Text('Hapus'),
                  // ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

/// Enum for sorting options
enum SortOption { byName, byStatus, byStatusThenName }