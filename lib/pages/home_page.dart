import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../widgets/empty_state.dart';
import 'add_task_page.dart';
import '../widgets/task_list_tile.dart';
import '../widgets/header_summary.dart';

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

class _HomePageState extends State<HomePage> {
  late List<Task> _tasks;
  SortOption _sortOption = SortOption.byStatusThenName;

  Task? _recentlyDeletedTask;
  int? _recentlyDeletedIndex;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // ----------------------------------------------------------------
  // LOAD TASKS
  // ----------------------------------------------------------------
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('tasks');

    if (stored != null) {
      final list = jsonDecode(stored) as List;
      _tasks = list.map((e) => Task.fromJson(e)).toList();
    } else {
      _tasks = widget.initialTasks.map((t) => t.copyWith()).toList();
    }

    _applySort();

    setState(() => _isLoading = false); // FIX: menutup loading
  }

  // ----------------------------------------------------------------
  // SAVE TASKS
  // ----------------------------------------------------------------
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _tasks.map((e) => e.toJson()).toList();
    prefs.setString('tasks', jsonEncode(jsonList));
  }

  // ----------------------------------------------------------------
  // SORT
  // ----------------------------------------------------------------
  void _applySort() {
    if (!mounted) return;

    setState(() {
      if (_sortOption == SortOption.byName) {
        _tasks.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      } else if (_sortOption == SortOption.byStatus) {
        _tasks.sort((a, b) =>
        a.completed == b.completed ? a.title.compareTo(b.title) : (a.completed ? 1 : -1));
      } else {
        _tasks.sort((a, b) {
          if (a.completed == b.completed) {
            return a.title.toLowerCase().compareTo(b.title.toLowerCase());
          }
          return a.completed ? 1 : -1;
        });
      }
    });
  }

  // ----------------------------------------------------------------
  // TOGGLE COMPLETE
  // ----------------------------------------------------------------
  void _toggleTaskCompleted(String id) {
    setState(() {
      final idx = _tasks.indexWhere((t) => t.id == id);
      if (idx != -1) {
        _tasks[idx].completed = !_tasks[idx].completed;
      }
    });

    _applySort();
    _saveTasks();
  }

  // ----------------------------------------------------------------
  // REMOVE WITH UNDO
  // ----------------------------------------------------------------
  void _removeTaskWithUndo(BuildContext context, String id, int index) {
    setState(() {
      _recentlyDeletedTask = _tasks[index];
      _recentlyDeletedIndex = index;
      _tasks.removeAt(index);
    });

    _saveTasks();

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tugas "${_recentlyDeletedTask?.title}" dihapus'),
        persist: false,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (_recentlyDeletedTask != null && _recentlyDeletedIndex != null) {
              setState(() {
                final insertIndex =
                _recentlyDeletedIndex!.clamp(0, _tasks.length);
                _tasks.insert(insertIndex, _recentlyDeletedTask!);

                _recentlyDeletedTask = null;
                _recentlyDeletedIndex = null;
              });
              _applySort();
              _saveTasks();
            }
          },
        ),
      ),
    );
  }

  // ----------------------------------------------------------------
  // OPEN ADD PAGE
  // ----------------------------------------------------------------
  Future<void> _openAddTaskPage() async {
    final newTask = await Navigator.of(context).push<Task>(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) =>
            FadeTransition(opacity: animation, child: AddTaskPage()),
        transitionsBuilder: (_, animation, __, child) {
          final offsetAnim =
          Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
              .animate(animation);
          return SlideTransition(
              position: offsetAnim,
              child: FadeTransition(opacity: animation, child: child));
        },
      ),
    );

    if (newTask != null) {
      setState(() {
        _tasks.add(newTask);
      });
      _applySort();
      _saveTasks();
    }
  }

  // ----------------------------------------------------------------
  // BUILD UI
  // ----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isLandscape = mq.orientation == Orientation.landscape;
    final bodyPadding = EdgeInsets.symmetric(
      horizontal: isLandscape ? 24 : 16,
      vertical: 12,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modern To-Do List'),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: widget.onToggleDarkMode,
          ),
          PopupMenuButton<SortOption>(
            onSelected: (opt) {
              setState(() => _sortOption = opt);
              _applySort();
            },
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: SortOption.byStatusThenName,
                checked: _sortOption == SortOption.byStatusThenName,
                child: const Text('Status → Nama'),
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
            ],
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: bodyPadding,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator()) // FIX
              : Column(
            children: [
              HeaderSummary(
                total: _tasks.length,
                completed: _tasks.where((t) => t.completed).length,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _tasks.isEmpty
                    ? const EmptyState()
                    : _buildTaskList(context),
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTaskPage,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: _tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final task = _tasks[index];
        return Dismissible(
          key: Key(task.id),
          confirmDismiss: (_) async {
            _removeTaskWithUndo(context, task.id, index);
            return false;
          },
          background: _buildBg(true),
          secondaryBackground: _buildBg(false),
          child: TaskListTile(
            task: task,
            onTap: () => _toggleTaskCompleted(task.id),
            onLongPress: () => _showTaskDetails(context, task),
          ),
        );
      },
    );
  }

  Widget _buildBg(bool left) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: left ? Alignment.centerLeft : Alignment.centerRight,
      color: Colors.redAccent,
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }

  void _showTaskDetails(BuildContext context, Task task) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            children: [
              ListTile(
                title: Text(task.title),
                subtitle: Text(task.description),
                trailing: Icon(task.completed
                    ? Icons.check_circle
                    : Icons.circle_outlined),
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _toggleTaskCompleted(task.id);
                    },
                    icon: const Icon(Icons.check),
                    label: Text(
                        task.completed ? 'Mark as Undone' : 'Mark as Done'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      final idx =
                      _tasks.indexWhere((t) => t.id == task.id);
                      if (idx != -1) {
                        _removeTaskWithUndo(context, task.id, idx);
                      }
                    },
                    child: const Text('Hapus'),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}

enum SortOption { byName, byStatus, byStatusThenName }
