import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ticklearn_app/app/router/app_router.dart';
import 'package:ticklearn_app/app/theme/app_theme.dart';
import 'package:ticklearn_app/config/app_config.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.read(appRouterProvider);
    debugPrint("app/app.dart");
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: AppConfig.instance.appName,
      theme: appTheme,
      routerConfig: router,
    );
  }
}
