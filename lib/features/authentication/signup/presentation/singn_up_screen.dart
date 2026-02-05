import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/utils/validators.dart';
import 'package:ticklearn_app/features/authentication/signup/application/signup_controller.dart';

class SingnUpScreen extends ConsumerStatefulWidget {
  const SingnUpScreen({super.key});

  @override
  ConsumerState<SingnUpScreen> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SingnUpScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    debugPrint('SignUp button pressed');

    final validationErrorNotifier = ref.read(signUpErrorProvider.notifier);
    final regSuccessful = ref.read(signUpSuccessful.notifier);
    final loadingNotifier = ref.read(signUpLoadingProvider.notifier);
    final authService = ref.read(authServiceProvider);

    // ------------------ VALIDATION ------------------
    String? validationError;
    if (_nameCtrl.text.trim().isEmpty) {
      validationError = 'Username is required';
    } else {
      validationError = Validators.validateEmail(_emailCtrl.text);
    }
    validationError ??= Validators.validatePassword(_passwordCtrl.text);

    if (validationError == null && _confirmPasswordCtrl.text.isEmpty) {
      validationError = 'Please confirm your password';
    } else if (validationError == null &&
        _passwordCtrl.text != _confirmPasswordCtrl.text) {
      validationError = 'Passwords do not match';
    }

    if (validationError != null) {
      // Show local validation error in the red box
      validationErrorNotifier.state = validationError;
      return;
    }

    // Clear previous validation errors before API call
    validationErrorNotifier.state = null;
    loadingNotifier.state = true;

    try {
      await authService.register(
        username: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        confirmPassword: _confirmPasswordCtrl.text,
      );

      if (!mounted) return;
      regSuccessful.state = 'Registration successful. Please login.';
      Future.delayed(const Duration(seconds: 10), () {
        ref.read(signUpSuccessful.notifier).state = null;
      });
      // context.go('/login'); // registration done -> login
    } catch (e) {
      // show backend error nicely
      validationErrorNotifier.state = e.toString();
    } finally {
      loadingNotifier.state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Sign Up Screen Build');

    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    // --------------------------------------------------
    final isLoading = ref.watch(signUpLoadingProvider);
    final errorText = ref.watch(signUpErrorProvider);
    final successText = ref.watch(signUpSuccessful);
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
                SizedBox(height: 10.h),
                if (errorText == null) ...{SizedBox(height: 50.h)},

                // Title
                Text('Sign Up', style: theme.textTheme.headlineLarge),

                SizedBox(height: 4.h),
                // Subtitle
                Text(
                  'Create an account to continue.',
                  style: theme.textTheme.bodyLarge!.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14.0,
                  ),
                ),

                // ---------------- Register Successful ----------------------
                if (errorText == null && successText != null) ...[
                  SizedBox(height: 10.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: Colors.green,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            successText,
                            style: TextStyle(
                              color: Colors.green.shade800,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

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
                SizedBox(height: 25.h),

                // Input fields
                Form(
                  // key: _formKey,
                  child: Column(
                    children: [
                      // NAME FIELD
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
                          controller: _nameCtrl,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.emailAddress,
                          cursorColor: AppColors.primary,
                          decoration: InputDecoration(
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                "assets/images/user_name.png",
                                height: 1,
                                width: 1,
                              ),
                            ),
                            labelText: 'FULL NAME',
                            labelStyle: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16.0,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),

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
                          textInputAction: TextInputAction.next,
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
                            labelText: 'PASSWORD',
                            labelStyle: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16.0,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 12.h),

                      // CONFIRM PASSWORD FIELD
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
                          controller: _confirmPasswordCtrl,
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
                            labelText: 'CONFIRM PASSWORD',
                            labelStyle: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16.0,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 25.h),
                      // Sign Up BUTTON
                      ElevatedButton(
                        onPressed: isLoading ? null : () => _handleSignUp(),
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
                                    'SIGN UP',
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

                SizedBox(height: 20.h),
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
                SizedBox(height: 8.h),
                // Sign Up by Google
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () {
                        debugPrint("SignUp by google pressed");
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
                      SizedBox(height: 6.h),
                      GestureDetector(
                        onTap: () {
                          context.go("/login");
                        },
                        child: Text.rich(
                          TextSpan(
                            text: "Already have an account? ",
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                            children: [
                              TextSpan(
                                text: 'Login',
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
