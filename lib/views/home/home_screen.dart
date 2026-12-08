import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../auth/LoginScreen.dart';
import '../settings/settings_screen.dart';
import '../../core/constants/app_colors.dart';
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService().logout();
    if (!context.mounted) return;

    // Remove all previous screens so back can't return to Home
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  PopupMenuItem<String> _menuItem(
      String value,
      IconData icon,
      String text, {
        Color? color,
      }) {
    final itemColor = color ?? AppColors.primary;

    return PopupMenuItem<String>(
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: itemColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: itemColor),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: color, // null keeps the normal text color
            ),
          ),
        ],
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          // Three dots menu
          PopupMenuButton<String>(
            position: PopupMenuPosition.under, // opens below the three dots
            offset: const Offset(0, 8), // small gap under the button
            icon: const Icon(Icons.more_vert),
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF1E1E1E)
                : Colors.white,
            surfaceTintColor: Colors.transparent, // removes the faint green tint
            elevation: 8,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            onSelected: (value) {
              if (value == 'settings') _openSettings(context);
              if (value == 'logout') _logout(context);
            },
            itemBuilder: (_) => [
              _menuItem('settings', Icons.settings_outlined, 'Settings'),
              PopupMenuDivider(
                height: 1,
                thickness: 1,
                color: Colors.grey.shade300, // change this color
                indent: 16, // space on the left
                endIndent: 16, // space on the right
              ),
              _menuItem('logout', Icons.logout, 'Logout', color: AppColors.error),
            ],
          ),
        ],
      ),
      body: const Center(child: Text('Home (coming soon)')),
    );
  }
}