import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:ticklearn_app/app/app.dart';
import 'package:ticklearn_app/config/app_config.dart';
import 'package:ticklearn_app/services/local_db_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.init(); // init config
  await LocalDbService.init();   // init Hive
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint("main.dart");
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: const App(),
      builder: (context, child) {
        debugPrint("build Screen-Utility");
        return child!;
      },
    );
  }
}
