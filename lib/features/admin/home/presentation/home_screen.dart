import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:ticklearn_app/app/constants/colors.dart';

import 'package:ticklearn_app/core/auth/auth_provider.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    debugPrint('Admin Home');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text(
          'Admin panel',
          style: TextStyle(color: AppColors.background),
        ),
        actions: [
          IconButton(
            color: AppColors.background,
            icon: const Icon(Icons.logout),
            onPressed: () async {
              debugPrint('LogOut button pressed');
              await ref.read(authProvider.notifier).logout();

              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: user == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 12.h),
                      Text(
                        "Coming Soon",
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: AppColors.primary),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Image.asset(
                          "assets/images/admin_coming_soon.png",
                          height: 230.h,
                        ),
                      ),
                      Text(
                        'NOTICE: ',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: AppColors.primary),
                      ),
                      Text(
                        'Panel Under Construction',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 8.h,
                          horizontal: 20.h,
                        ),
                        child: Text(
                          "The admin panel is currently undergoing necessary maintenance and upgrades. Access is temporarily unavailable.",
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 8.h,
                          horizontal: 20.h,
                        ),
                        child: Text(
                          'Please exit the panel. We apologize for the inconvenience.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      // Text('Email: ${user.email}'),
                      // const SizedBox(height: 8),
                      // Text('Roles: ${user.roles.join(', ')}'),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
