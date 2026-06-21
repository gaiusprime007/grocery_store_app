// import 'dart:async';
// import 'dart:convert';
// import 'package:grocery_store_app/constants/api_constants.dart';
// import 'package:grocery_store_app/services/token_manager.dart';
// import 'package:http/http.dart' as http;


// class ApiClient {
//   final TokenManager _tokenManager;

//   bool _isRefreshing = false;
//   final List<Completer<String?>> _pendingRefreshes = [];

//   ApiClient(this._tokenManager);

//   // ─── Public request entry point ────────────────────────────────────────────

//   Future<http.Response> request({
//     required String method,
//     required String path,
//     Map<String, dynamic>? body,
//     Map<String, String>? queryParams,
//     bool isAuthRequest = false,
//   }) async {
//     final token = isAuthRequest ? null : await _tokenManager.getAccessToken();
//     print(
//         '[API] Token: ${token != null ? "${token.substring(0, 20)}..." : "NULL"}');

//     // ─── Decode JWT payload for debugging ──────────────────────
//     if (token != null) {
//       try {
//         final parts = token.split('.');
//         if (parts.length == 3) {
//           String p = parts[1].replaceAll('-', '+').replaceAll('_', '/');
//           switch (p.length % 4) {
//             case 2:
//               p += '==';
//               break;
//             case 3:
//               p += '=';
//               break;
//           }
//           final payload = jsonDecode(utf8.decode(base64Decode(p)));
//           print(
//               '[JWT] role=${payload['role']} userId=${payload['sub'] ?? payload['id']} exp=${payload['exp']}');
//         }
//       } catch (e) {
//         print('[JWT] Failed to decode: $e');
//       }
//     }
//     final uri = _buildUri(path, queryParams);
//     final headers = _buildHeaders(token);

//     print('[API] --> $method $uri');
//     if (body != null) print('[API] Body: $body');

//     final response = await _send(method, uri, headers, body).timeout(Duration(seconds: 15));

//     print('[API] <-- ${response.statusCode} $uri');
//     print('[API] Response body: ${response.body}');

//     if (response.statusCode == 401 && !isAuthRequest) {
//       return _handle401(
//         method: method,
//         path: path,
//         body: body,
//         queryParams: queryParams,
//       );
//     }

//     return response;
//   }

//   // ─── Multipart (for feed image/video uploads) ──────────────────────────────

//   Future<http.Response> multipartRequest({
//     required String method,
//     required String path,
//     Map<String, String>? fields,
//     String? filePath,
//     String fileField = 'media',
//   }) async {
//     final token = await _tokenManager.getAccessToken();
//     final uri = _buildUri(path, null);

//     final req = http.MultipartRequest(method, uri);
//     if (token != null && token.isNotEmpty) {
//       req.headers['Authorization'] = 'Bearer $token';
//     }
//     if (fields != null) req.fields.addAll(fields);
//     if (filePath != null) {
//       // req.files.add(await http.MultipartFile.fromPath(fileField, filePath));
//       final mimeType = _getMimeType(filePath);
//       req.files.add(await http.MultipartFile.fromPath(
//         fileField,
//         filePath,
//         contentType: mimeType,
//       ));
//     }

//     final streamed = await req.send();
//     final response = await http.Response.fromStream(streamed);

//     print('[API] <-- ${response.statusCode} $uri');

//     if (response.statusCode == 401) {
//       // Refresh and retry multipart
//       final newToken = await _refreshToken();
//       if (newToken == null) {
//         await _tokenManager.clearTokens();
//         throw Exception('Session expired. Please sign in again.');
//       }
//       final retry = http.MultipartRequest(method, uri);
//       retry.headers['Authorization'] = 'Bearer $newToken';
//       if (fields != null) retry.fields.addAll(fields);
//       if (filePath != null) {
//         retry.files.add(await http.MultipartFile.fromPath(fileField, filePath));
//       }
//       final retryStreamed = await retry.send();
//       return http.Response.fromStream(retryStreamed);
//     }

//     return response;
//   }

//   // ─── 401 handling ──────────────────────────────────────────────────────────

//   Future<http.Response> _handle401({
//     required String method,
//     required String path,
//     Map<String, dynamic>? body,
//     Map<String, String>? queryParams,
//   }) async {
//     print('[API] 401 received — attempting token refresh');

//     final newToken = await _refreshToken();

//     if (newToken == null) {
//       await _tokenManager.clearTokens();
//       throw Exception('Session expired. Please sign in again.');
//     }

//     print('[API] Token refreshed — retrying request');
//     final uri = _buildUri(path, queryParams);
//     final headers = _buildHeaders(newToken);
//     return _send(method, uri, headers, body);
//   }

//   // ─── Token refresh (with queue for concurrent requests) ────────────────────

//   Future<String?> _refreshToken() async {
//     if (_isRefreshing) {
//       print('[API] Refresh already in progress — queuing request');
//       final completer = Completer<String?>();
//       _pendingRefreshes.add(completer);
//       return completer.future;
//     }

//     _isRefreshing = true;
//     print('[API] Starting token refresh');

//     try {
//       final refreshToken = await _tokenManager.getRefreshToken();
//       final accessToken = await _tokenManager.getAccessToken();
//       print(
//           '[API] getRefreshToken: ${refreshToken != null ? "${refreshToken.substring(0, 20)}..." : "NULL"}');
//       print(
//           '[API] getAccessToken: ${accessToken != null ? "${accessToken.substring(0, 20)}..." : "NULL"}');

//       if (refreshToken == null || refreshToken.isEmpty) {
//         print('[API] No refresh token found');
//         _resolvePending(null);
//         return null;
//       }

//       final uri = _buildUri(ApiConstants.refreshToken, null);
//       final response = await http.post(
//         uri,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'refreshToken': refreshToken}),
//       );

//       print('[API] Refresh response ${response.statusCode}: ${response.body}');

//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         final json = jsonDecode(response.body) as Map<String, dynamic>;

//         // Handle both flat and nested response shapes
//         final data = json['data'] as Map<String, dynamic>? ?? json;
//         final newAccess = data['accessToken'] as String?;
//         final newRefresh = data['refreshToken'] as String?;

//         if (newAccess != null) {
//           await _tokenManager.saveTokens(accessToken:newAccess, refreshToken:newRefresh!);
//           print('[API] Tokens saved successfully');
//           _resolvePending(newAccess);
//           return newAccess;
//         }
//       }

//       print('[API] Refresh failed — status ${response.statusCode}');
//       _resolvePending(null);
//       return null;
//     } catch (e) {
//       print('[API] Refresh exception: $e');
//       _resolvePending(null);
//       return null;
//     } finally {
//       _isRefreshing = false;
//     }
//   }

//   void _resolvePending(String? token) {
//     for (final c in _pendingRefreshes) {
//       c.complete(token);
//     }
//     _pendingRefreshes.clear();
//   }

//   // ─── Helpers ───────────────────────────────────────────────────────────────

//   Uri _buildUri(String path, Map<String, String>? queryParams) {
//     final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/$'), '');
//     final cleanPath = path.startsWith('/') ? path : '/$path';
//     final uri = Uri.parse('$base$cleanPath');
//     return queryParams != null && queryParams.isNotEmpty
//         ? uri.replace(queryParameters: queryParams)
//         : uri;
//   }

//   Map<String, String> _buildHeaders(String? token) => {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//         if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
//       };

//   Future<http.Response> _send(
//     String method,
//     Uri uri,
//     Map<String, String> headers,
//     Map<String, dynamic>? body,
//   ) {
//     final encoded = body != null ? jsonEncode(body) : null;
//     switch (method.toUpperCase()) {
//       case 'GET':
//         return http.get(uri, headers: headers);
//       case 'POST':
//         return http.post(uri, headers: headers, body: encoded);
//       case 'PATCH':
//         return http.patch(uri, headers: headers, body: encoded);
//       case 'PUT':
//         return http.put(uri, headers: headers, body: encoded);
//       case 'DELETE':
//         return http.delete(uri, headers: headers);
//       default:
//         throw Exception('Unsupported HTTP method: $method');
//     }
//   }

//   http.MediaType? _getMimeType(String filePath) {
//     final ext = filePath.split('.').last.toLowerCase();
//     switch (ext) {
//       case 'jpg':
//       case 'jpeg':
//         return http.MediaType('image', 'jpeg');
//       case 'png':
//         return http.MediaType('image', 'png');
//       case 'mp4':
//         return http.MediaType('video', 'mp4');
//       case 'mov':
//         return http.MediaType('video', 'quicktime');
//       case '3gp':
//         return http.MediaType('video', '3gpp');
//       default:
//         return null;
//     }
//   }
// }
