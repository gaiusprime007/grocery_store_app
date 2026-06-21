// import 'dart:convert';
// import 'package:grocery_store_app/constants/api_constants.dart';
// import 'package:http/http.dart' as http;


// class TokenRefreshService {
//   Future<Map<String, dynamic>?> refreshToken(String refreshToken) async {
//     try {
//       final uri =
//           Uri.parse('${ApiConstants.baseUrl}${ApiConstants.refreshToken}');
//       final response = await http
//           .post(
//             uri,
//             headers: {'Content-Type': 'application/json'},
//             body: jsonEncode({'refresh-tokens': refreshToken}),
//           )
//           .timeout(const Duration(seconds: 15));

//       print('[TokenRefreshService] Status: ${response.statusCode}');
//       print('[TokenRefreshService] Body: ${response.body}');

//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         return jsonDecode(response.body) as Map<String, dynamic>;
//       }
//       return null;
//     } catch (e) {
//       print('[TokenRefreshService] Error: $e');
//       return null;
//     }
//   }

//   static TokenRefreshService create() => TokenRefreshService();
// }
