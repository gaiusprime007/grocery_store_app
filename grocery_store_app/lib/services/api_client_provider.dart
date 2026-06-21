// import 'package:grocery_store_app/services/api_factory.dart';
// import 'package:grocery_store_app/services/token_manager.dart';


// class ApiClientProvider {
//   static ApiClient? _instance;
//   static final _tokenManager = TokenManager();

//   static ApiClient get instance {
//     _instance ??= ApiClient(_tokenManager);
//     return _instance!;
//   }

//   // Used by multipart requests that bypass ApiClient.request()
//   static Future<String?> getToken() => _tokenManager.getAccessToken();

//   // Call this on logout to reset state
//   static void reset() => _instance = null;
// }