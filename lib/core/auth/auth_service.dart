import 'package:dio/dio.dart';

import 'package:ticklearn_app/core/auth/token_storage.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';
import 'package:ticklearn_app/models/auth_user.dart';

// Handles all authentication API calls (login, logout)
class AuthService {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  AuthService({required Dio dio, required TokenStorage tokenStorage})
    : _dio = dio,
      _tokenStorage = tokenStorage;

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        AccountEndpoints.login,
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      final user = AuthUser.fromJson(data);
      // full user snapshot
      await _tokenStorage.saveAuthUser(user);
      return user;
    } on DioException catch (e) {
      // Convert DioException -> AppException
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error during login. Please try again.',
      );
    }
  }

  Future<void> logout({String? email}) async {
    try {
      final token = await _tokenStorage.readSessionToken();

      // Only call backend if we have both email and token
      if (email != null &&
          email.isNotEmpty &&
          token != null &&
          token.isNotEmpty) {
        await _dio.post(
          AccountEndpoints.logout,
          data: {'email': email, 'sessionToken': token},
        );
      }
    } catch (_) {
      // Ignore network
    } finally {
      await _tokenStorage.clearAuthUser();
    }
  }

  // Used for auto-login on app start
  Future<AuthUser?> getSavedAuthUser() {
    return _tokenStorage.readAuthUser();
  }

  // Used by Dio interceptor to attach token to outgoing requests.
  Future<String?> getSavedSessionToken() {
    return _tokenStorage.readSessionToken();
  }

  // signUp
  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      await _dio.post(
        AccountEndpoints.register,
        data: {
          'username': username,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
        },
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error during signup. Please try again.',
      );
    }
  }

  // Fetch fresh user details from server, especially roles.
  Future<AuthUser> refreshUserFromServer(AuthUser localUser) async {
    try {
      final response = await _dio.get(
        AccountEndpoints.details(localUser.email),
      );
      final data = response.data as Map<String, dynamic>;

      final rolesJson = data['roles'] as List<dynamic>?;

      final refreshedRoles = rolesJson != null
          ? rolesJson.map((e) => e.toString()).toList()
          : localUser.roles;

      return AuthUser(
        email: localUser.email,
        username: localUser.username,
        roles: refreshedRoles,
        sessionToken: localUser.sessionToken,
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Failed to refresh user info. Please try again.',
      );
    }
  }
}
