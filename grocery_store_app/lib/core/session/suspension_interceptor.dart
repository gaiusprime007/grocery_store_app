import 'package:flutter_api_services/flutter_api_services.dart';

import 'session_bus.dart';

/// Signs the user out the moment the backend says their account is suspended.
///
/// A suspended account comes back as **403**, not 401, so the client's
/// `onAuthFailed` hook (which only fires for an unrecoverable 401) never
/// runs — the app would show an error on one screen and otherwise carry on
/// as if still signed in. The backend rejects every subsequent request, so
/// staying "logged in" is only a misleading UI state.
///
/// Anything else that returns 403 (a farm touching a customer-only endpoint,
/// say) is left alone: only a suspension ends the session.
class SuspensionInterceptor extends ApiInterceptor {
  const SuspensionInterceptor();

  static bool _looksSuspended(String? message) {
    final m = (message ?? '').toLowerCase();
    return m.contains('suspend');
  }

  @override
  Future<ApiException> onError(ApiException error) async {
    if (error.type == ApiErrorType.forbidden &&
        _looksSuspended(error.message)) {
      // Carries the backend's wording through, so the login screen can show
      // the actual reason the account was suspended.
      SessionBus.instance.expired(error.message);
    }
    return error;
  }
}
