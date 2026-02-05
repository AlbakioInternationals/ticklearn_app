import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/utils/validators.dart';
import 'package:ticklearn_app/features/authentication/Login/application/login_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    debugPrint('Login button pressed');

    final errorNotifier = ref.read(loginErrorProvider.notifier);
    final loadingNotifier = ref.read(loginLoadingProvider.notifier);
    final authNotifier = ref.read(authProvider.notifier);

    // ------------------ VALIDATION ------------------
    String? validationError;

    validationError = Validators.validateEmail(_emailCtrl.text);
    // If the `validationError` is currently null, then assign it
    validationError ??= Validators.loginValidatePassword(_passwordCtrl.text);

    if (validationError != null) {
      errorNotifier.state = validationError;
      return;
    }
    errorNotifier.state = null;
    loadingNotifier.state = true;

    try {
      // ------------------ LOGIN CALL ------------------
      await authNotifier.login(_emailCtrl.text.trim(), _passwordCtrl.text);

      if (!mounted) return;

      final newState = ref.read(authProvider);

      if (newState.errorMessage != null) {
        errorNotifier.state = newState.errorMessage;
        return;
      }

      // Login successful - explicitly navigate based on user role
      if (newState.isAdmin) {
        context.go('/a/home');
      } else if (newState.isUser) {
        context.go('/u/selectClass');
      }
    } finally {
      if (mounted) {
        loadingNotifier.state = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Login Screen Build');

    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    // --------------------------------------------------
    final isLoading = ref.watch(loginLoadingProvider);
    final errorText = ref.watch(loginErrorProvider);
    // --------------------------------------------------

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg_login.png'),
            fit: BoxFit.fill,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 35.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 30.h),

                // Logo
                Center(
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 190,
                    height: 190,
                  ),
                ),
                SizedBox(height: 15.h),

                // Title
                Text('Login', style: theme.textTheme.headlineLarge),

                // Subtitle
                Text(
                  'Please sign in to continue.',
                  style: theme.textTheme.bodyLarge!.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14.0,
                  ),
                ),

                // -------- error message box --------------------
                if (errorText != null) ...[
                  SizedBox(height: 10.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    // margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            errorText,
                            style: TextStyle(
                              color: Colors.red.shade800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: 15.h),

                // Input fields
                Form(
                  // key: _formKey,
                  child: Column(
                    children: [
                      // EMAIL FIELD
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey,
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TextFormField(
                          controller: _emailCtrl,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.emailAddress,
                          cursorColor: AppColors.primary,
                          decoration: InputDecoration(
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                "assets/images/email.png",
                                height: 1,
                                width: 1,
                              ),
                            ),
                            labelText: 'EMAIL',
                            labelStyle: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16.0,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),

                      // PASSWORD FIELD
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey,
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TextFormField(
                          controller: _passwordCtrl,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          cursorColor: AppColors.primary,
                          decoration: InputDecoration(
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(9.0),
                              child: Image.asset(
                                "assets/images/password.png",
                                height: 1,
                                width: 1,
                              ),
                            ),
                            suffixIcon: TextButton(
                              onPressed: () => context.go('/forgot'),
                              child: Text(
                                "FORGOT",
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            labelText: 'PASSWORD',
                            labelStyle: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16.0,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 25.h),
                      // LOGIN BUTTON
                      ElevatedButton(
                        onPressed: isLoading ? null : () => _handleLogin(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: EdgeInsets.symmetric(
                            horizontal: 25.w,
                            vertical: 13.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                          elevation: 0,
                        ),
                        child: isLoading
                            ? SizedBox(
                                height: 20.h,
                                width: 20.h,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.background,
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'LOGIN',
                                    style: TextStyle(
                                      color: AppColors.background,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Icon(
                                    Icons.arrow_forward_outlined,
                                    color: AppColors.background,
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                // OR
                Row(
                  children: const [
                    Expanded(
                      child: Divider(thickness: 1, color: AppColors.primary),
                    ),
                    SizedBox(width: 12),
                    Text('or'),
                    SizedBox(width: 12),
                    Expanded(
                      child: Divider(thickness: 1, color: AppColors.primary),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                // Sign Up by Google
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        debugPrint("Login by google pressed");
                      },
                      borderRadius: BorderRadius.circular(30),
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: const Color(0xFFEFF5E9),
                        child: Image.asset("assets/images/google_logo.png"),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 25.h),

                // Bottom Links
                Center(
                  child: Column(
                    children: [
                      // GestureDetector(
                      //   onTap: () {
                      //     debugPrint("GUEST");
                      //   },
                      //   child: Text.rich(
                      //     TextSpan(
                      //       text: 'Continue as ',
                      //       style: TextStyle(
                      //         fontSize: 16,
                      //         color: AppColors.textPrimary,
                      //       ),
                      //       children: [
                      //         TextSpan(
                      //           text: 'GUEST',
                      //           style: TextStyle(
                      //             color: AppColors.primary,
                      //             fontWeight: FontWeight.bold,
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                      SizedBox(height: 6.h),
                      GestureDetector(
                        onTap: () {
                          context.go('/signup');
                        },
                        child: Text.rich(
                          TextSpan(
                            text: "Don't have an account? ",
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                            children: [
                              TextSpan(
                                text: 'Sign up',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
