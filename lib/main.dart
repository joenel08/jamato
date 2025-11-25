import 'package:flutter/material.dart';
import 'package:jamato/about.dart';
import 'package:jamato/splash_screen.dart';
import 'package:jamato/home_screen.dart';
import 'package:jamato/dashboard_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/dashboard': (context) => const DashboardPage(),
        '/about': (context) => const AboutPage(),
      },
    );
  }
}
