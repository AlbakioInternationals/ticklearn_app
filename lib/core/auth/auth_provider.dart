import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import 'package:ticklearn_app/app/constants/roles.dart';
import 'package:ticklearn_app/config/app_config.dart';
import 'package:ticklearn_app/core/auth/auth_service.dart';
import 'package:ticklearn_app/core/auth/token_storage.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/models/auth_user.dart';
import 'package:ticklearn_app/services/local_db_service.dart';

// ---------------------------------------------------------------------------
// Main auth provider: widgets watch this to react to login/logout.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final service = ref.read(authServiceProvider);
  return AuthNotifier(service);
});

// ---------------------------------------------------------------------------
// Provides a single AuthService instance that uses Dio + TokenStorage.
final authServiceProvider = Provider<AuthService>((ref) {
  final dio = ref.read(dioProvider);
  final storage = ref.read(tokenStorageProvider);
  return AuthService(dio: dio, tokenStorage: storage);
});

// ---------------------------------------------------------------------------
// Global Dio instance configured with base URL + auth headers.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.instance.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  final tokenStorage = ref.read(tokenStorageProvider);
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.readSessionToken();
        // final user = await tokenStorage.readAuthUser();
        options.headers['Content-Type'] = 'application/json';
        if (token != null && token.isNotEmpty) {
          // options.headers['Authorization'] = 'Bearer $token';
          options.headers['sessionToken'] = token;
        }

        // un-comment if backend needs it
        // if (user != null) options.headers['email'] = user.email;

        return handler.next(options);
      },
    ),
  );

  // Optional logging in debug mode only.
  bool enableLogs = false;
  assert(enableLogs = true); // Set to true only in debug builds.
  if (enableLogs) {
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }
  return dio;
});

// ---------------------------------------------------------------------------
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

// ---------------------------------------------------------------------------
// Immutable auth state used by AuthNotifier.
class AuthState {
  final bool isLoading;
  final AuthUser? user;
  final String? errorMessage;

  const AuthState({
    required this.isLoading,
    required this.user,
    required this.errorMessage,
  });

  factory AuthState.initial() {
    return const AuthState(isLoading: false, user: null, errorMessage: null);
  }

  bool get isAuthenticated => user != null;

  bool get isAdmin =>
      user?.roles.any((role) => role.toLowerCase() == AppRoles.admin) ?? false;

  bool get isUser =>
      user?.roles.any((role) => role.toLowerCase() == AppRoles.user) ?? false;

  AuthState copyWith({bool? isLoading, AuthUser? user, String? errorMessage}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

// ---------------------------------------------------------------------------
// Handles auth events and updates AuthState.
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(AuthState.initial());

  // Used by Splash to set a restored/verified user directly.
  void setUser(AuthUser user) {
    state = state.copyWith(user: user, errorMessage: null, isLoading: false);
  }

  // Called when user presses "Login" button.
  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final user = await _authService.login(email: email, password: password);
      state = state.copyWith(isLoading: false, user: user, errorMessage: null);
    } catch (e) {
      String msg;
      if (e is AppException) {
        msg = e.message;
      } else {
        msg = 'Something went wrong. Please try again.';
      }

      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  //clears storage + in-memory user.
  // Future<void> logout() async {
  //   // state = state.copyWith(isLoading: true, errorMessage: null);

  //   final email = state.user?.email;
  //   await _authService.logout(email: email);

  //   state = AuthState.initial();
  // }
  Future<void> logout() async {
    // Make app feel instant: router + UI update immediately
    final email = state.user?.email;
    state = AuthState.initial(); // or AuthState.unauthenticated()

    // Cleanup in background (don’t block UI)
    unawaited(_cleanup(email));
  }

  Future<void> _cleanup(String? email) async {
    try {
      // Server logout (invalidate token, session, etc.)
      await _authService.logout(email: email);
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (e) {
      throw const UnknownAppException('Logout failed. Please try again.');
    }

    // Local app reset (Hive, cache, selected class)
    try {
      await LocalDbService.clearUserData();
    } catch (e) {
      throw const UnknownAppException(
        'Logged out, but failed to clear local data.',
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Easy access to current user only.
final currentUserProvider = Provider<AuthUser?>((ref) {
  final state = ref.watch(authProvider);
  return state.user;
});

// ---------------------------------------------------------------------------
// Easy access to whether user is authenticated.
final isAuthenticatedProvider = Provider<bool>((ref) {
  final state = ref.watch(authProvider);
  return state.isAuthenticated;
});
