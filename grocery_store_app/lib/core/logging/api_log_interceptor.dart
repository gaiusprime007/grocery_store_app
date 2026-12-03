import 'package:flutter_api_services/flutter_api_services.dart';

import 'app_logger.dart';

/// Logs every API request, response and error through the app's [log].
///
/// Registered on the single [ApiClient] in the service locator, so you see
/// exactly what goes out and comes back at every point.
class ApiLogInterceptor extends ApiInterceptor {
  const ApiLogInterceptor();

  @override
  Future<ApiRequest> onRequest(ApiRequest request) async {
    final method = request.method.name.toUpperCase();
    log.i('→ $method ${request.url}');
    if (request.queryParams != null && request.queryParams!.isNotEmpty) {
      log.d('  query: ${request.queryParams}');
    }
    if (request.body != null) {
      log.d('  body: ${_redact(request.body!)}');
    }
    if (request.files != null && request.files!.isNotEmpty) {
      log.d('  files: ${request.files!.map((f) => f.fileName).toList()}');
    }
    return request;
  }

  @override
  Future<ApiResponse> onResponse(ApiResponse response) async {
    final ok = response.isSuccess;
    final line = '← ${response.statusCode}';
    final preview = _preview(response.data);
    if (ok) {
      log.d('$line  $preview');
    } else {
      log.w('$line  $preview');
    }
    return response;
  }

  @override
  Future<ApiException> onError(ApiException error) async {
    log.e(
      '✕ ${error.type.name} (${error.statusCode ?? 'no status'}): ${error.message}',
    );
    if (error.body != null) log.e('  body: ${_preview(error.body)}');
    return error;
  }

  String _preview(dynamic data) {
    if (data == null) return '(no body)';
    final s = data.toString();
    return s.length > 600 ? '${s.substring(0, 600)}…' : s;
  }

  /// Avoid logging obvious secrets in request bodies — including nested card
  /// details, which must never touch the logs.
  Map<String, dynamic> _redact(Map<String, dynamic> body) {
    const secret = {
      'otp', 'password', 'token', 'access_token', 'refresh_token',
      'pin', 'number', 'cvv', 'expiry_month', 'expiry_year', 'card',
    };
    return {
      for (final e in body.entries)
        e.key: secret.contains(e.key.toLowerCase())
            ? '•••'
            : e.value is Map<String, dynamic>
                ? _redact(e.value as Map<String, dynamic>)
                : e.value,
    };
  }
}
