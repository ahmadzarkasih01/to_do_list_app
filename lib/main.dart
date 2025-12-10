import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/task.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const MyApp());
}

/// StatefulWidget: Root app that holds theme (Light/Dark)
class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

/// State for MyApp - contains theme toggling and app-level state (keperluan demo)
class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;

  // App-level seed tasks (in-memory)
  final List<Task> _initialTasks = <Task>[
    Task(id: '1', title: 'Belanja mingguan', description: 'Susu, roti, telur', completed: false),
    Task(id: '2', title: 'Baca dokumentasi Flutter', description: 'Baca halaman State Management', completed: true),
    Task(id: '3', title: 'Kirim laporan', description: 'Kirim sebelum jam 5 sore', completed: false),
  ];

  @override
  void initState() {
    super.initState();
    _loadDarkModePreference(); // ⬅️ Load dark mode saat app dibuka
  }

  Future<void> _loadDarkModePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('darkMode') ?? false; // default: false
    });
  }

  Future<void> _saveDarkModePreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
  }

  void _toggleDarkMode() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    _saveDarkModePreference(_isDarkMode);  // ⬅️ Simpan ke SharedPreferences
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Modern To-Do List',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        scaffoldBackgroundColor: Colors.white,
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),

      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,

      home: HomePage(
        initialTasks: _initialTasks,
        isDarkMode: _isDarkMode,
        onToggleDarkMode: _toggleDarkMode, // ⬅️ gunakan fungsi baru
      ),
    );
  }
}










