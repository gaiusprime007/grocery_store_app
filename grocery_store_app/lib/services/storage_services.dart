// // storage/storage_manager.dart
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:grocery_store_app/models/auth_model/user_model.dart';

// class StorageManager {
//   static const _userKey = 'logged_in_user';
//   static const _isLoggedInKey = 'is_logged_in';

 

 

//   /// Save user
//   Future<void> saveUserLocally(UserModel user) async {
//     final prefs = await SharedPreferences.getInstance();

//     await prefs.setString(_userKey, jsonEncode(user.toJson()));

//     await prefs.setBool(_isLoggedInKey, true);
//   }

//   /// Get user
//   static Future<UserModel?> getLocalUser() async {
//     final prefs = await SharedPreferences.getInstance();

//     final data = prefs.getString(_userKey);

//     if (data == null) return null;

//     return UserModel.fromJson(jsonDecode(data));
//   }

//   /// Check login state
//   Future<bool> isLoggedIn() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getBool(_isLoggedInKey) ?? false;
//   }

//   /// Clear session
//   Future<void> clearSession() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//   }
// }
