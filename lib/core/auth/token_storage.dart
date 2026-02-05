import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

import 'package:ticklearn_app/models/auth_user.dart';

class TokenStorage {
  final FlutterSecureStorage _storage;

  TokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(); // if storage is null, create a new secure storage instance

  static const String _keySessionToken = 'session_token';
  static const String _keyAuthUser = 'auth_user';

  // Save full AuthUser snapshot (email, username, roles, sessionToken).
  // This is used for auto-login on app start.
  Future<void> saveAuthUser(AuthUser user) async {
    final jsonString = jsonEncode(user.toJson());
    await _storage.write(key: _keyAuthUser, value: jsonString);
    // Also store sessionToken under its own key for interceptors.
    await _storage.write(key: _keySessionToken, value: user.sessionToken);
  }

  Future<AuthUser?> readAuthUser() async {
    final jsonString = await _storage.read(key: _keyAuthUser);
    if (jsonString == null) return null;

    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      return AuthUser.fromJson(map);
    } catch (_) {
      // If stored data is corrupted, treat as no user
      return null;
    }
  }

  // Read token for auto-login or API calls (used by Dio interceptor)
  Future<String?> readSessionToken() async {
    return _storage.read(key: _keySessionToken);
  }

  Future<void> clearAuthUser() async {
    await _storage.delete(key: _keyAuthUser);
    await _storage.delete(key: _keySessionToken);
  }
}
