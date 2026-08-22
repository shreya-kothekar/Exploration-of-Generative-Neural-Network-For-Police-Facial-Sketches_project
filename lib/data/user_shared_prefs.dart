import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:ai_face_sketch/models/UserModel.dart';

class UserSharedPrefs {
  static const String _key = 'user';

  // Save user (create)
  static Future<void> create(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json.encode(user.toMap()));
  }

  // Update user (overwrite)
  static Future<void> update(UserModel user) async {
    await create(user); // same as create (overwrite existing)
  }

  // Get user
  static Future<UserModel?> get() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return null;
    return UserModel.fromMap(json.decode(data));
  }

  // Delete user
  static Future<void> delete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
