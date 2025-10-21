import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserInfo {
  String name;
  String ein;
  String workstation;
  String supervisorName;
  String supervisorEmail;
  String ccEmail;
  String greeting;

  UserInfo({
    required this.name,
    required this.ein,
    required this.workstation,
    required this.supervisorName,
    required this.supervisorEmail,
    required this.ccEmail,
    required this.greeting,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'ein': ein,
    'workstation': workstation,
    'supervisorName': supervisorName,
    'supervisorEmail': supervisorEmail,
    'ccEmail': ccEmail,
    'greeting': greeting,
  };

  factory UserInfo.fromMap(Map<String, dynamic> map) => UserInfo(
    name: map['name'],
    ein: map['ein'],
    workstation: map['workstation'],
    supervisorName: map['supervisorName'],
    supervisorEmail: map['supervisorEmail'],
    ccEmail: map['ccEmail'],
    greeting: map['greeting'],
  );
}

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
