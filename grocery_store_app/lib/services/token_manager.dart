// // storage/token_manager.dart
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// class TokenManager {
//   static const _storage = FlutterSecureStorage();

//   static const _accessTokenKey = 'access_token';
//   static const _refreshTokenKey = 'refresh_token';

//   /// Save tokens
//  Future<void> saveTokens({
//     required String accessToken,
//     required String refreshToken,
//   }) async {
//     await _storage.write(key: _accessTokenKey, value: accessToken);

//     await _storage.write(key: _refreshTokenKey, value: refreshToken);
//   }

//   /// Get access token
//   Future<String?> getAccessToken() {
//     return _storage.read(key: _accessTokenKey);
//   }

//   Future<String?> getRefreshToken() {
//     return _storage.read(key: _refreshTokenKey);
//   }

//   /// Clear tokens (logout)
//  Future<void> clearTokens() async {
//     await _storage.delete(key: _accessTokenKey);
//     await _storage.delete(key: _refreshTokenKey);
//   }
// }
