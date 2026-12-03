import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../core/storage/local_store.dart';
import '../../../models/auth_model/auth_model.dart';
import '../../../models/auth_model/user_model.dart';

/// Messenger for everything auth. The Bloc/Cubits only ever talk to this.
///
/// Token persistence + refresh is owned by `flutter_api_services`
/// (`ApiClient.saveTokens` / `SharedPrefsTokenStorage`). This API issues a
/// single JWT (no refresh token), so we save it as the access token.
class AuthRepository {
  AuthRepository({required this.api, required this.store});

  final ApiClient api;
  final LocalStore store;

  /// Helper: pull the user object out of the backend envelope. The API returns
  /// `{ success, user: {...} }`; some endpoints use `{ data: {...} }`.
  Map<String, dynamic> _unwrap(Map<String, dynamic> body) {
    final user = body['user'];
    if (user is Map<String, dynamic>) return user;
    final data = body['data'];
    return data is Map<String, dynamic> ? data : body;
  }

  // ─── Account-type (role) — local until the backend returns one on /users/me ──
  static const _roleKey = 'account_role';

  /// Remember the chosen account type (User vs Farm) so routing survives
  /// restarts and a returning user lands on the right home.
  Future<void> setLocalRole(UserRole role) =>
      store.setString(_roleKey, role.name);

  UserRole? _localRole() {
    final raw = store.getString(_roleKey);
    if (raw == UserRole.admin.name) return UserRole.admin;
    if (raw == UserRole.customer.name) return UserRole.customer;
    return null;
  }

  /// Prefer the server role; otherwise fall back to the locally chosen one.
  UserModel _withRole(UserModel user) {
    if (user.isAdmin) return user; // server already says admin
    final local = _localRole();
    return local != null ? user.copyWith(role: local) : user;
  }

  /// Step 1 — request a sign-in code.
  ///
  /// By phone number, or by [email] as an alternate route into the same
  /// account. The account is still identified by its phone number server-side;
  /// email just resolves to it, so the code and the verify step are identical
  /// either way.
  Future<OtpRequestResult> requestOtp(
    String phoneNumber, {
    String? email,
  }) async {
    final byEmail = email != null && email.isNotEmpty;
    final res = await api.post(
      path: ApiConstants.requestOtp,
      requiresAuth: false,
      body: byEmail ? {'email': email} : {'phone_number': phoneNumber},
    );
    final result = OtpRequestResult.fromJson(res.asMap);
    if (!res.isSuccess || !result.success) {
      throw ApiException(
        message: result.message ?? 'Could not send the verification code.',
        type: ApiErrorType.unknown,
        statusCode: res.statusCode,
      );
    }
    return result;
  }

  /// Step 2 — verify [otp] for [phoneNumber]. On success, persists the JWT and
  /// caches the user, then returns the authenticated [UserModel].
  ///
  /// On sign-up the registration screen also passes the chosen account type and
  /// profile; the backend applies them and returns the correct role.
  Future<UserModel> verifyOtp({
    required String phoneNumber,
    required String otp,

    /// Set when the code was requested by email: the client has no phone
    /// number to send back, so the server resolves the account from this.
    String? emailLogin,
    UserRole? accountRole,
    String? firstName,
    String? lastName,
    String? email,
    String? farmName,
    String? ownerName,
    String? location,
    bool isBranch = false,
    String? branchName,
  }) async {
    final res = await api.post(
      path: ApiConstants.verifyOtp,
      requiresAuth: false,
      body: {
        if (emailLogin != null && emailLogin.isNotEmpty)
          'email_login': emailLogin
        else
          'phone_number': phoneNumber,
        'otp': otp,
        // 'farm' = seller, 'user' = shopper (backend maps to role).
        if (accountRole != null)
          'account_type': accountRole == UserRole.admin ? 'farm' : 'user',
        if (firstName != null && firstName.isNotEmpty) 'first_name': firstName,
        if (lastName != null && lastName.isNotEmpty) 'last_name': lastName,
        if (email != null && email.isNotEmpty) 'email': email,
        if (farmName != null && farmName.isNotEmpty) 'farm_name': farmName,
        if (ownerName != null && ownerName.isNotEmpty) 'owner_name': ownerName,
        if (location != null && location.isNotEmpty) 'location': location,
        if (isBranch) 'is_branch': true,
        if (branchName != null && branchName.isNotEmpty)
          'branch_name': branchName,
      },
    );
    final auth = AuthResponseModel.fromJson(res.asMap);
    if (!res.isSuccess || !auth.success || auth.token == null) {
      throw ApiException(
        message: auth.message ?? 'Invalid or expired code.',
        type: ApiErrorType.unauthorized,
        statusCode: res.statusCode,
      );
    }

    await api.saveTokens(accessToken: auth.token!);

    final user = _withRole(
      auth.user ?? const UserModel(), // verify usually embeds the user
    );
    await store.cacheJson(CacheKeys.me, user.toJson());
    return user;
  }

  /// Fetch the current user (`/users/me`). Falls back to cached data offline.
  Future<UserModel> getCurrentUser() async {
    try {
      final res = await api.get(path: ApiConstants.currentUser);
      if (res.isSuccess) {
        final user = _withRole(UserModel.fromJson(_unwrap(res.asMap)));
        await store.cacheJson(CacheKeys.me, user.toJson());
        return user;
      }
      throw ApiException(
        message: 'Could not load your profile.',
        type: ApiErrorType.unknown,
        statusCode: res.statusCode,
      );
    } on ApiException {
      final cached = store.readJson(CacheKeys.me);
      if (cached is Map<String, dynamic>) {
        return _withRole(UserModel.fromJson(cached));
      }
      rethrow;
    }
  }

  /// Update the signed-in user's profile (name, email).
  ///
  /// Local-first: attempts `PATCH /users/me`, but if the backend hasn't shipped
  /// that endpoint yet it still merges the changes into the cached user so the
  /// UI reflects them. Swap-in is automatic once the backend responds 2xx.
  Future<UserModel> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    UserRole? role,
  }) async {
    // `account_type` lets the backend route a new sign-up to the right role.
    final accountType = role == null
        ? null
        : (role == UserRole.admin ? 'farm' : 'user');
    final body = {
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (email != null) 'email': email,
      if (accountType != null) 'account_type': accountType,
    };

    UserModel? serverUser;
    try {
      final res = await api.patch(path: ApiConstants.updateProfile, body: body);
      if (res.isSuccess && res.data != null) {
        serverUser = UserModel.fromJson(_unwrap(res.asMap));
      }
    } on ApiException {
      // Endpoint not available yet — fall through to local merge.
    }

    final current = _cachedUser();
    var merged = (serverUser ?? current ?? const UserModel()).copyWith(
      firstName: firstName ?? serverUser?.firstName ?? current?.firstName,
      lastName: lastName ?? serverUser?.lastName ?? current?.lastName,
      email: email ?? serverUser?.email ?? current?.email,
    );
    merged = _withRole(role != null ? merged.copyWith(role: role) : merged);
    await store.cacheJson(CacheKeys.me, merged.toJson());
    return merged;
  }

  UserModel? _cachedUser() {
    final cached = store.readJson(CacheKeys.me);
    return cached is Map<String, dynamic> ? UserModel.fromJson(cached) : null;
  }

  /// Whether a token exists in secure storage.
  Future<bool> hasSession() async => (await api.accessToken) != null;

  /// Clear tokens + local caches (incl. the local account-type override).
  Future<void> logout() async {
    await api.clearTokens();
    await store.clearCache(CacheKeys.me);
    await store.clearCache(CacheKeys.cart);
    await store.remove(_roleKey);
  }
}
