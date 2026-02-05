import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';
import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/application/edit_profile_controller.dart';
import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/presentation/widgets/body.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint("Build Edit Profile Screen");

    return Consumer(
      builder: (context, ref, child) {
        return Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  // SCROLL BEHAVIOR
                  floating: true, // reappears when scrolling up
                  snap: true, // snaps into view
                  pinned: false,

                  expandedHeight: 140, // height when expanded
                  flexibleSpace: FlexibleSpaceBar(
                    background: TickLearnAppBar(
                      leadingActionIcon: Icons.close,

                      onLeadingActionTap: () async {
                        await ref
                            .read(editProfileControllerProvider.notifier)
                            .skip();

                        if (!context.mounted) return;
                        context.go('/u/selectClass');
                        // context.go('/u/home');
                      },

                      leadingTitleIcon: Icons.person,
                      subtitle: "Edit your profile!",
                      subtitleColor: AppColors.textPrimary,
                      subtitleFontSize: 24.0,
                      actionAsset: 'assets/images/logo_icon.png',
                      actionAssetHeight: 120,
                      height: 140,
                      background: AppColors.ticklearnAppBar,
                    ),
                  ),
                ),
              ];
            },

            // BODY (scrolls under appbar)
            body: const EditProfileBody(),
          ),
        );
      },
    );
  }
}


/*
Behavior Options:
- Scroll away & reappear  -->   floating: true, snap: true
- Stick to top            -->   pinned: true
- Collapse smoothly       -->   expandedHeight + FlexibleSpaceBar
- Fully hide on scroll    -->   floating: false, pinned: false

Most apps used:
  *******************
  * floating: true, *
  * snap: true,     *
  * pinned: false,  *
  *******************
*/