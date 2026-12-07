import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../auth/LoginScreen.dart';
import '../../core/storage/token_storage.dart';
import '../home/home_screen.dart';
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {


  @override
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () async {
      final token = await TokenStorage.read();
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
          token != null ? const HomeScreen() : const LoginScreen(),
        ),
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
