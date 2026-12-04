import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../auth/LoginScreen.dart';
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {


  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      // Later: check the saved token here and go to HomeScreen if logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,

        systemNavigationBarColor: Colors.white,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,

        systemNavigationBarContrastEnforced: false,
      ),
    );
    return Scaffold(
      body: Center(
        child: Image.asset(
          'assets/images/logo1.png',
          width: 150,
        ),
      ),
    );
  }
}
