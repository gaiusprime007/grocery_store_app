// import 'package:flutter_api_services/flutter_api_services.dart';
// import 'package:grocery_store_app/constants/api_constants.dart';
// import 'package:grocery_store_app/models/auth_model/user_model.dart';

// class AuthRepo {
//   final ApiClient api;

//   AuthRepo({required this.api});

//   // Check if user is New
//   // Future<bool> checkUserStatus(String phone) async {
//   //   final res = apiClient.g
//   // }

//   Future<UserModel?> getCurrentUser() async {
//     try {
//       final resp = await api.get(
//         path: ApiConstants.currentUser,
//         requiresAuth: true,
//         timeout: Duration(seconds: 30),
//       );
//       print('Current user: $resp');

//       if (resp.isSuccess) {
//         final data = resp.asMap['data'];
//         final user = UserModel.fromJson(data);

//         return user;
//       }

   
//     } on ApiException {}
//     return null;
//     // Response
//   }

//   // Send OTP
//   Future<Map<String, dynamic>> sendOTP(String phone) async {
//     final resp = await api.post(
//       path: ApiConstants.requestOtp,
//       body: {'phone': phone},
//     );
//     if (resp.statusCode == 200) {
//       final data = resp.asMap['data']['items'];
//       final user = Map<String, dynamic>.from(data as Map);

//       await api.saveTokens(accessToken: resp.asMap['access_token']);
//       return user;
//     }

//     throw Exception('Failed to send OTP');
//   }



//   Future<Map<String, dynamic>> verifyOTP(String phone ,String otp) async {
//     final resp = await api.post(
//       path: ApiConstants.verifyOtp,
//       body: {'phone': phone, 'otp':otp},
//     );
//     if (resp.statusCode == 200) {
//       final data = resp.asMap['user'];
//       final user = Map<String, dynamic>.from(data as Map);

//       await api.saveTokens(accessToken: resp.asMap['access_token']);
//       return user;
//     }

//     throw Exception('Failed to send OTP');
//   }

  
// }
