import 'package:ticklearn_app/app/constants/strings.dart';

class Env {
  // Read from --dart-define or use default values
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'dev',
  );

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://ticklearn.ai/api',
  );

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: AppStrings.appName,
  );
}
