import 'package:flutter/material.dart';
import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/presentation/widgets/body.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint("Build Profile Screen");

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              // SCROLL BEHAVIOR
              floating: true, // reappears when scrolling up
              snap: true, // snaps into view
              pinned: false,
              surfaceTintColor: Colors.transparent,

              expandedHeight: 130, // height when expanded
              flexibleSpace: FlexibleSpaceBar(
                background: TickLearnAppBar(
                  leadingActionIcon: Icons.person,
                  leadingActionIconColor: AppColors.primary,
                  title: "My Profile",
                  titleFontSize: 24.0,
                  subtitle: "This is all about you!",
                  subtitleFontSize: 20.0,
                  actionAsset: 'assets/images/logo_icon.png',
                  actionAssetHeight: 130,
                  height: 130,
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
  }
}
