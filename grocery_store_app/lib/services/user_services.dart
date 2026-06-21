// import 'dart:convert';

// import 'package:grocery_store_app/models/auth_model/user_model.dart';
// import 'package:grocery_store_app/services/storage_services.dart';
// import 'package:http/http.dart' as http;

// class UserServices {
//   final http.Client _http;
//   final StorageManager _storageServices;

//   const UserServices(this._http, this._storageServices);

//   factory UserServices.create() {
//     return UserServices(http.Client(), StorageManager());
//   }

//   // Future<UserModel?> getCurrentUser() async {
//   //   final url = Uri.parse('baseUrl/users/me');

//   //   try {
//   //     final response = await http.get(url);
//   //     if (response.statusCode == 200) {
//   //       final data = jsonDecode(response.body) as Map<String, dynamic>;
//   //       return UserModel.fromJson(data);
//   //     }
//   //   } catch (e) {}
//   // }

//   Future<UserModel?> getCurrentUser(int id) async {
//     final url = Uri.parse('baseUrl');

//     try {
//       final response = await http.get(url);
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);

//         final user = UserModel.fromJson(data);
//         _storageServices.saveUserLocally(user);
//       }
//     } catch (e) {
//       print('unable to fetch user $e');
//     }
//     return null;
//   }

//   // Update user
//   Future<UserModel?> updateUser(UserModel user) async {
//     final url = Uri.parse('');

//     try {
//       final response = await http.patch(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(user.toJson()),
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         return UserModel.fromJson(data);
//       }
//     } catch (e) {
//       print('unable to update user profile $e');
//     }
//     return null;
//   }
// }
