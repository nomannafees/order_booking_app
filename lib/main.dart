import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'views/auth/LoginScreen.dart';
import 'views/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('MAIN: start');
  await setupTheme();
  debugPrint('MAIN: theme done');

  String? token;
  try {
    token = await TokenStorage.read();
  } catch (e) {
    debugPrint('MAIN: token error $e');
  }
  debugPrint('MAIN: token done, calling runApp');

  runApp(MyApp(isLoggedIn: token != null));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        return MaterialApp(
          title: 'Hexalogicx Order Booker',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
          builder: (context, child) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final icons = isDark ? Brightness.light : Brightness.dark;

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: icons,
                systemNavigationBarColor: isDark ? const Color(0xFF121212) : Colors.white,
                systemNavigationBarIconBrightness: icons,
                systemNavigationBarContrastEnforced: false,
              ),
              child: child!,
            );
          },
        );
      },
    );
  }
}