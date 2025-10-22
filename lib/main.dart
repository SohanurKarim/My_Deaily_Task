import 'package:flutter/material.dart';
import 'notification/services/notification_service.dart';
import 'pages/splash_screen.dart';
import 'pages/task_home_page.dart';
import 'utils/user_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notifications first
  await NotificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  bool _isLoading = true;
  bool _hasUserInfo = false;

  @override
  void initState() {
    super.initState();
    _checkUserInfo();
  }

  /// Check if user info exists in local storage
  Future<void> _checkUserInfo() async {
    final exists = await UserStorage.hasUserInfo();
    await Future.delayed(const Duration(seconds: 2)); // splash delay
    setState(() {
      _hasUserInfo = exists;
      _isLoading = false;
    });
  }

  /// Switch between dark and light mode
  void _toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  /// Called after user info setup completed
  void _onSetupComplete() {
    setState(() {
      _hasUserInfo = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Task Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: _isLoading
          ? SplashScreen(
        onSetupComplete: _onSetupComplete,
        toggleTheme: _toggleTheme,
      )
          : _hasUserInfo
          ? TaskHomePage(toggleTheme: _toggleTheme)
          : SplashScreen(
        onSetupComplete: _onSetupComplete,
        toggleTheme: _toggleTheme,
      ),
    );
  }
}

