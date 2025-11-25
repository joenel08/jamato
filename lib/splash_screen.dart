import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacementNamed('/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFFF514E), // Set the background color
        child: Center(
          child: SizedBox(
            width: MediaQuery.of(context).size.width *
                0.4, // 40% of the screen width
            child: Image.asset(
                'assets/jomato_logo.png'), // Ensure you have the logo image in your assets folder
          ),
        ),
      ),
    );
  }
}
