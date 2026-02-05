import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/core/network/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/features/user/select_class/application/select_class_controller.dart';

class SelectClassScreen extends StatelessWidget {
  const SelectClassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('Select Class Screen Build');

    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/select_class_bg.png'),
            fit: BoxFit.fill,
          ),
        ),
        child: SafeArea(
          child: Consumer(
            builder: (context, ref, _) {
              final state = ref.watch(selectClassControllerProvider);
              final controller = ref.read(
                selectClassControllerProvider.notifier,
              );

              // Auto-reload when connectivity restored
              ref.listen<AsyncValue<bool>>(isOnlineProvider, (prev, next) {
                final wasOffline = prev?.valueOrNull == false;
                final isNowOnline = next.valueOrNull == true;

                if (wasOffline &&
                    isNowOnline &&
                    (state.error != null || state.classes.isEmpty)) {
                  controller.load();
                }
              });

              // Load once (only when empty + not loading + no error)
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (state.classes.isEmpty &&
                    !state.loading &&
                    state.error == null) {
                  controller.load();
                }
              });

              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 28.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Header (unchanged)
                      Container(
                        height: 130.0,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(32.r),
                            topRight: Radius.circular(32.r),
                          ),
                          color: AppColors.primary,
                          shape: BoxShape.rectangle,
                        ),
                        child: const Center(
                          child: Text(
                            "Choose your Grade",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 28,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 20.h),

                      // Error message (only when NOT loading and no cache)
                      if (state.error != null &&
                          state.classes.isEmpty &&
                          !state.loading)
                        Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: Text(
                            state.error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                      // Loading only when no cache available
                      if (state.loading && state.classes.isEmpty)
                        Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: const CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),

                      // Dynamic responsive buttons
                      Wrap(
                        spacing: 18.w,
                        runSpacing: 18.h,
                        alignment: WrapAlignment.center,
                        children: state.classes.map((c) {
                          return _ClassButton(
                            label: c.buttonText,
                            onPressed: state.loading
                                ? null
                                : () async {
                                    debugPrint("${c.name} pressed");
                                    await controller.rememberSelectedClass(
                                      c.id,
                                    );

                                    if (!context.mounted) return;

                                    context.go('/u/home/${c.id}');
                                  },
                          );
                        }).toList(),
                      ),

                      SizedBox(height: 12.h),

                      // Empty state (if API returns [])
                      if (!state.loading &&
                          state.classes.isEmpty &&
                          state.error == null)
                        Padding(
                          padding: EdgeInsets.only(top: 14.h),
                          child: Text(
                            'Classes are not available right now.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BUTTON (UI unchanged)
class _ClassButton extends StatelessWidget {
  const _ClassButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 140,
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: BoxBorder.fromLTRB(
              bottom: const BorderSide(
                width: 6.0,
                color: Color.fromARGB(255, 79, 148, 142),
              ),
            ),
            color: const Color.fromARGB(255, 179, 243, 233),
          ),
        ),
        Positioned(
          height: 65,
          width: 128,
          left: 6.0,
          top: -8,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: const Border(
                bottom: BorderSide(
                  width: 6.0,
                  color: Color.fromARGB(255, 138, 139, 165),
                ),
              ),
            ),
            child: TextButton(
              onPressed: onPressed,
              style: ButtonStyle(
                backgroundColor: const WidgetStatePropertyAll(
                  Color.fromARGB(255, 197, 197, 218),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
