import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';

// Screens listen to this, so a new photo shows up everywhere at once
final ValueNotifier<UserModel?> userNotifier = ValueNotifier(null);

class UserStorage {
  UserStorage._();

  static const _key = 'user_info';

  // Saves the complete user object (as JSON text)
  static Future<void> save(Map<String, dynamic> userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(userJson));
    userNotifier.value = UserModel.fromJson(userJson);
  }

  // Reads the saved user (null if nothing is saved)
  static Future<UserModel?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_key);
      if (text == null) return null;

      final json = jsonDecode(text);
      return json is Map<String, dynamic> ? UserModel.fromJson(json) : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    userNotifier.value = null;
  }
}