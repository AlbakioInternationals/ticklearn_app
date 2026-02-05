import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/app/router/coordinators/user_coordinator.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer({super.key});
  final _nav = const UserNavCoordinator();

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        buttonPadding: EdgeInsets.symmetric(horizontal: 10),
        title: Text(
          "Logout",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          "Are you sure you want to logout?",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
            child: const Text(
              "Cancel",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            // style: TextButton.styleFrom(foregroundColor: Colors.red),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text(
              "Logout",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref.read(authProvider.notifier).logout();
    } catch (e) {
      if (!context.mounted) return;

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Logout Failed"),
          content: Text(
            e is AppException ? e.message : 'Unexpected error occurred.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("Drawer Build");
    final islandscape = MediaQuery.of(context).orientation;
    return Drawer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TickLearnAppBar(
            leadingActionIcon: Icons.arrow_back,
            onLeadingActionTap: () => _nav.pop(context),
            title: "Tick Learn",
            subtitle: "MAIN MENU",
            titleFontSize: 26.0,
            subtitleFontSize: 18.0,
            actionAsset: islandscape == Orientation.landscape
                ? null
                : "assets/images/logo_icon.png",
            height: 132,
            background: AppColors.ticklearnAppBar,
          ),

          Expanded(
            child: SafeArea(
              top: false, // header already handles top
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(height: 4.h),
                  _tabButton(
                    title: "Summary",
                    icon: Icons.grid_view,
                    onTap: () => _nav.pushSummary(context),
                  ),
                  _tabButton(
                    title: "Alarm",
                    icon: Icons.access_alarm,
                    onTap: () => _nav.pushAlarms(context),
                  ),
                  _tabButton(
                    title: "Saved",
                    icon: Icons.bookmarks_outlined,
                    onTap: () => _nav.pushSaved(context),
                  ),

                  SizedBox(height: 10.h),
                  Divider(height: 1.h, color: Colors.grey.shade300),
                  SizedBox(height: 10.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      "QUIZZES",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),

                  _tabButton(
                    title: "Make Your Own Quiz",
                    icon: Icons.quiz_outlined,
                    onTap: () => _nav.pushOwnQuiz(context),
                  ),
                  _tabButton(
                    title: "Quick Test",
                    icon: Icons.flash_on_outlined,
                    onTap: () => _nav.pushQuickTest(context),
                  ),

                  SizedBox(height: 10.h),
                  Divider(height: 1.h, color: Colors.grey.shade300),
                  SizedBox(height: 20.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      "SETTINGS",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),

                  Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                    child: ExpansionTile(
                      maintainState:
                          true, // reduces expansion glitches on rotate
                      tilePadding: EdgeInsets.symmetric(horizontal: 20.w),
                      childrenPadding: EdgeInsets.symmetric(horizontal: 6.w),
                      leading: Icon(
                        Icons.settings,
                        size: 29,
                        color: AppColors.textPrimary,
                      ),
                      title: Text(
                        "Settings",
                        style: TextStyle(
                          fontSize: 21,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      visualDensity: const VisualDensity(
                        horizontal: -4,
                        vertical: -4,
                      ),
                      children: [
                        _tabButton(
                          title: "Personal details",
                          icon: Icons.person_outline_rounded,
                          onTap: () {
                            _nav.pop(context);
                            _nav.goProfile(context);
                          },
                        ),
                        _tabButton(
                          title: "Change password",
                          icon: Icons.lock_outline_rounded,
                          onTap: () => _nav.pushChangePassword(context),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 10.h),
                  Divider(height: 1.h, color: Colors.grey.shade300),
                  SizedBox(height: 10.h),
                  Consumer(
                    builder: (context, ref, child) {
                      debugPrint("Build the Logout Button in drawer");
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 12.h,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12.r),
                          onTap: () => _handleLogout(context, ref),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 10.h,
                              horizontal: 10.w,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.power_settings_new_sharp,
                                  color: Colors.red,
                                  size: 28,
                                ),
                                SizedBox(width: 10.w),
                                const Text(
                                  "Logout",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 2.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        splashColor: const Color.fromARGB(48, 0, 0, 0),
        child: Padding(
          // ✅ FIX: use .h for vertical padding (prevents landscape inflation)
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          child: Row(
            children: [
              Icon(icon, size: 28, color: AppColors.textPrimary),
              SizedBox(width: 10.w),

              // ✅ FIX: constrain text, prevent next line wrapping
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 20, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
