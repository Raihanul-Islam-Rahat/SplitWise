import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/group.dart';

class StorageService {
  static const String _groupsKey = 'splitmate-data';
  static const String _userIdKey = 'splitmate-user-id';

  static Future<List<Group>> loadGroups() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_groupsKey);
      if (jsonString == null) return [];

      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => Group.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveGroups(List<Group> groups) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = groups.map((group) => group.toJson()).toList();
      await prefs.setString(_groupsKey, jsonEncode(jsonList));
    } catch (e) {
      // Handle error silently
    }
  }

  static Future<String> getUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString(_userIdKey);
      if (userId == null) {
        userId = DateTime.now().millisecondsSinceEpoch.toString();
        await prefs.setString(_userIdKey, userId);
      }
      return userId;
    } catch (e) {
      return DateTime.now().millisecondsSinceEpoch.toString();
    }
  }
}