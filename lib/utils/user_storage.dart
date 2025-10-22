import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/userInfo_model.dart';

class UserStorage {
  static const _key = 'user_info';

  static Future<void> saveUserInfo(UserInfo user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(user.toMap()));
  }

  static Future<UserInfo?> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return null;
    return UserInfo.fromMap(jsonDecode(data));
  }

  static Future<bool> hasUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_key);
  }
}
