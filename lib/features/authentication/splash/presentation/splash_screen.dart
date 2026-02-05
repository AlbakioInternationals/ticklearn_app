import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ticklearn_app/app/constants/roles.dart';
import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/models/auth_user.dart';
import 'package:ticklearn_app/services/local_db_service.dart';

// It decides whether to auto-login or go to Login screen.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    debugPrint("Call the _handleStartup");
    super.initState();
    // Wrap _handleStartup in error handler to prevent silent failures
    _handleStartup().catchError((error, stackTrace) {
      debugPrint("Error in _handleStartup: $error");
      debugPrint("StackTrace: $stackTrace");
      // Ensure we always navigate somewhere, even if there's an error
      if (mounted) {
        context.go('/login');
      }
    });
  }

  // Startup logic:
  // 1) Read saved AuthUser (if any)
  // 2) If none → go /login
  // 3) If exists:
  //    - Ask server for fresh roles
  //    - If roles changed → logout + /login
  //    - If roles same → setUser + navigate to correct home
  Future<void> _handleStartup() async {
    debugPrint("Run the _handleStartup");
    final authService = ref.read(authServiceProvider);
    final authNotifier = ref.read(authProvider.notifier);

    // Load saved user snapshot from secure storage
    final AuthUser? storedUser = await authService.getSavedAuthUser();

    if (!mounted) return;

    // No previous session → go to login
    if (storedUser == null) {
      context.go('/login');
      return;
    }

    try {
      // Try to ask server for fresh user info (roles, etc.)
      final refreshedUser = await authService.refreshUserFromServer(storedUser);

      // Compare roles, if different, force logout (role changed on backend)
      final localRolesSorted = List<String>.from(storedUser.roles)..sort();
      final serverRolesSorted = List<String>.from(refreshedUser.roles)..sort();

      final bool rolesChanged = !listEquals(
        localRolesSorted,
        serverRolesSorted,
      );

      if (rolesChanged) {
        await authNotifier.logout();
        if (!mounted) return;
        context.go('/login');
        return;
      }

      // Roles same → accept refreshedUser and continue
      authNotifier.setUser(refreshedUser);

      if (!mounted) return;
      _goToHomeForRoles(refreshedUser.roles);
    } on AppException catch (e) {
      // 5) If network/timeout → OFFLINE MODE: trust storedUser, NO LOGOUT
      if (e is NetworkException || e is TimeoutAppException) {
        authNotifier.setUser(storedUser);

        if (!mounted) return;
        _goToHomeForRoles(storedUser.roles);
        return;
      }

      // Only logout if the server clearly says token is invalid
      if (e is UnauthorizedException) {
        await authNotifier.logout();
        if (!mounted) return;
        context.go('/login');
        return;
      }

      // For server issues, keep the user logged in (better UX)
      authNotifier.setUser(storedUser);
      if (!mounted) return;
      _goToHomeForRoles(storedUser.roles);
      return;
    } catch (_) {
      await authNotifier.logout();
      if (!mounted) return;
      context.go('/login');
    }
  }

  void _goToHomeForRoles(List<String> roles) {
    final lower = roles.map((r) => r.toLowerCase()).toList();

    if (lower.contains(AppRoles.admin)) {
      context.go('/a/home');
      return;
    }

    if (lower.contains(AppRoles.user)) {
      // ADD THIS CHECK
      final box = LocalDbService.settings;
      final bool profileComplete = box.get(
        'profileComplete',
        defaultValue: false,
      );

      if (profileComplete) {
        context.go('/u/selectClass');
      } else {
        context.go('/u/editProfile');
      }
      return;
    }

    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("Build the Splash Screen...");
    final size = MediaQuery.of(context).size;

    return Container(
      width: size.width,
      height: size.height,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/bg_login.png'),
          fit: BoxFit.fill,
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/logo.png', width: 190, height: 190),
              SizedBox(height: 30),
              CircularProgressIndicator(color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
