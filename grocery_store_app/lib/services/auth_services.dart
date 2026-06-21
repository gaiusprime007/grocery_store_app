// import 'package:grocery_store_app/services/api_client_provider.dart';
// import 'package:http/http.dart' as http;

// class AuthServices {
//   final _client = ApiClientProvider.instance;

//   Future<http.Response> requestOtp(String phone) {
//     final response = _client.request(
//       isAuthRequest: true,
//       method: 'POST',
//       path: '',
//       body: {'phone': phone},
//     );

//     return response;
//   }
// }




// // import 'dart:convert';

// // import 'package:grocery_store_app/models/auth_model/auth_model.dart';
// // import 'package:grocery_store_app/models/auth_model/user_model.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:http/http.dart';

// // class AuthServices {


// //   AuthServices();

// //   factory AuthServices.create() {
// //     return AuthServices();
// //   }

// //   // Check if user is registered
// //   Future<bool> checkUserStatus(String phone) async {
// //     final url = Uri.parse('user');

// //     try {
// //       final response = await http.get(url);

// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         if (data['isNewUser']) {
// //           return data;
// //         }

        
// //       }
// //     } catch (e) {
// //       print('User check error: $e');
// //     }
// //     return false;
// //   }

 

// //   // Send OTP
// //   Future<Map<String, dynamic>> requestOtp(String phone) async {
// //     // url
// //     // Endpoint
// //     final url = Uri.parse('');

// //     final Map<String, String> header = {'Content-Type': 'application/json'};

// //     try {
// //       final response = await http.post(url, headers: header);

// //       final resp = response.body as Map<String, dynamic>;

// //       return _handleApiRespnse(response, AuthRequest.fromJson(resp));

// //       // if (!data) return;
// //     } catch (e) {
// //       print('Send OTP error: $e');
// //       rethrow;
// //     }
// //   }

// //   Future<AuthResponseModel?> verifyOtp({
// //     required String phone,
// //     required String otp,
// //   }) async {
// //     final url = Uri.parse('uri');

// //     try {
// //       final response = await http.post(
// //         url,
// //         headers: {'Content-Type': 'application/json'},
// //       );

// //       if (response.statusCode == 200) {
// //         final data = jsonDecode(response.body);
// //         return AuthResponseModel.fromJson(data);
// //       }
// //     } catch (e) {
// //       print('Verify OTP error $e');
// //     }
// //     return null;
// //     // rethrow;
// //   }

// //   // create user
// //   Future<AuthResponseModel?> register(UserModel user) async {
// //     // url
// //     final url = Uri.parse('');

// //     try {
// //       final response = await http.post(
// //         url,
// //         headers: {'Content-Type': 'application/json'},
// //         // body: jsonEncode(user.toJson()),
// //       );

// //       if (response.statusCode == 200 || response.statusCode == 201) {
// //         final data = jsonDecode(response.body);
// //         return AuthResponseModel.fromJson(data);
// //       }
// //     } catch (e) {
// //       print('error creating user $e');
// //     }
// //     return null;
// //   }

// //   // Fetch user
// // }
// //  Map<String, dynamic> _handleApiRespnse(Response resp, dynamic jsonData) {
// //     switch (resp.statusCode) {
// //       case 200:
// //         print('[UserServices]  SUCCESS.${resp.body}');
// //         jsonData = json.decode(resp.body);
// //         return jsonData;

// //       case 400:
// //         print('[UserServices]   BAD REQUEST (400)');
// //         throw Exception('Bad request: ${resp.body}');

// //       case 401:
// //         print('[UserServices]   UNAUTHORIZED (401) - Token invalid/expired');
// //         throw Exception('Unauthorized: Token invalid');

// //       case 403:
// //         print('[UserServices]  FORBIDDEN (403) - Access denied');
// //         throw Exception('Forbidden: ${resp.statusCode}');

// //       case 404:
// //         print('[UserServices] ❓ NOT FOUND (404)');
// //         throw Exception('User not found');

// //       case 500:
// //         print('[UserServices]  SERVER ERROR (500)');
// //         throw Exception('Server error: ${resp.body}');

// //       default:
// //         print('[UserServices]   UNHANDLED STATUS: ${resp.statusCode}');
// //         throw Exception('Unexpected error: ${resp.statusCode} ${resp.body}');
// //     }
// //   }
