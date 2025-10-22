import 'package:flutter/material.dart';
import 'user_info_page.dart';
import 'task_home_page.dart';

class SplashScreenWrapper extends StatefulWidget {
  final bool hasUserInfo;
  final VoidCallback toggleTheme;

  const SplashScreenWrapper({
    super.key,
    required this.hasUserInfo,
    required this.toggleTheme,
  });

  @override
  State<SplashScreenWrapper> createState() => _SplashScreenWrapperState();
}

class _SplashScreenWrapperState extends State<SplashScreenWrapper> {
  @override
  void initState() {
    super.initState();
    _navigateAfterSplash();
  }

  Future<void> _navigateAfterSplash() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final nextPage = widget.hasUserInfo
        ? TaskHomePage(toggleTheme: widget.toggleTheme)
        : UserInfoPage(toggleTheme: widget.toggleTheme);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => nextPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.blueAccent,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 80, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'Welcome to Daily Task Tracker',
              style: TextStyle(fontSize: 20, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
