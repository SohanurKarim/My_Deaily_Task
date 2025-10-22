import 'package:flutter/material.dart';
import 'package:my_task/pages/splash_screen.dart';
import 'utils/user_storage.dart';
import 'notification/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

  void _toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<bool> _checkUserInfo() async {
    return await UserStorage.hasUserInfo();
  }


  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkUserInfo(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              backgroundColor: Colors.blueAccent,
              body: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          );
        }

        final hasUserInfo = snapshot.data!;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Daily Task Tracker',
          themeMode: _themeMode,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: SplashScreenWrapper(
            hasUserInfo: hasUserInfo, // ✅ pass this
            toggleTheme: _toggleTheme,
          ),
        );
      },
    );
  }
}
