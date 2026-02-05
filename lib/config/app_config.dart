import 'package:ticklearn_app/config/env.dart';

class AppConfig {
  final String environment;
  final String baseUrl;
  final String appName;

  const AppConfig({
    required this.environment,
    required this.baseUrl,
    required this.appName,
  });

  static late final AppConfig instance;

  // Initialize before runApp()
  static Future<void> init() async {
    instance = AppConfig(
      environment: Env.environment,
      baseUrl: Env.baseUrl,
      appName: Env.appName,
    );
  }
}
