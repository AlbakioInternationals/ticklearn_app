import 'package:go_router/go_router.dart';

import 'package:ticklearn_app/core/auth/auth_provider.dart';

String? authGuard({
  required AuthState authState,
  required GoRouterState state,
}) {
  final bool isLoggedIn = authState.isAuthenticated;
  final bool isAdmin = authState.isAdmin;
  final bool isUser = authState.isUser;

  final String location = state.matchedLocation;

  // Public routes that do not require authentication.
  final bool isAuthRoute =
      location == '/login' || location == '/signup' || location == '/forgot';
  final bool isSplashRoute = location == '/splash';
  final bool isPublicRoute = isAuthRoute || isSplashRoute;

  // Not logged in
  if (!isLoggedIn) {
    // Allow splash + login + signup
    if (isPublicRoute) {
      return null;
    }
    return '/login';
  }

  // Logged in and hitting public routes (splash/login/signup)
  if (isLoggedIn && isPublicRoute) {
    if (isAdmin) {
      return '/a/home';
    }
    if (isUser) {
      return '/u/selectClass';
    }
    return null;
  }

  // Problem in web (user write manually)/in app UI using context.go("/a/home") by mistake
  // Solution:
  //    isUser == true
  //    And user tries to open an admin route:
  //    location.startsWith('/a')  → true
  //    Redirect to
  //    return '/u/home';
  //    return '/u/selectClass';
  if (isUser && location.startsWith('/a')) {
    return '/u/selectClass';
  }
  if (isAdmin && location.startsWith('/u')) {
    return '/a/home';
  }

  // No redirect needed
  return null;
}
