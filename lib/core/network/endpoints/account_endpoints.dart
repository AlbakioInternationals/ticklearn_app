//  . suffixe of every api comments show it's used in the app
class AccountEndpoints {
  // ---------- 1. Account  API ----------
  // 1. Health check
  static const String ping = '/AccountApi/ping';
  // 2. Register new user.
  static const String register = '/AccountApi/register';
  // 3. Login (returns sessionToken + roles).
  static const String login = '/AccountApi/login';
  // 4. Get user profile by email.
  static String profile(String email) => '/AccountApi/profile/$email';
  // 5/6. Edit profile (with or without picture).
  static const String editProfile = '/AccountApi/edit-profile';
  // 7. Get user details by email (includes roles).
  static String details(String email) => '/AccountApi/details/$email';
  // 8. Forgot password → send OTP to email
  static const String forgotPassword = '/AccountApi/forgot-password';
  // 9. Reset password using OTP
  static const String resetPassword = '/AccountApi/reset-password';
  // 10. Logout (email + sessionToken in body).
  static const String logout = '/AccountApi/logout';
}
