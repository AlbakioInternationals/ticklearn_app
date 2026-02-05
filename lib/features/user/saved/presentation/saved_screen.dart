import 'package:flutter/material.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/app/router/coordinators/user_coordinator.dart';
import 'package:ticklearn_app/features/user/saved/presentation/widgets/body.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});
  final _nav = const UserNavCoordinator();

  @override
  Widget build(BuildContext context) {
    debugPrint("Build Saved Screen");

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              automaticallyImplyLeading: false,
              // SCROLL BEHAVIOR
              floating: true, // reappears when scrolling up
              snap: true, // snaps into view
              pinned: false,
              surfaceTintColor: Colors.transparent,

              expandedHeight: 130, // height when expanded
              flexibleSpace: FlexibleSpaceBar(
                background: TickLearnAppBar(
                  leadingActionIcon: Icons.arrow_back,
                  onLeadingActionTap: () => _nav.pop(context),
                  title: "Saved Items",
                  titleColor: AppColors.primary,
                  titleFontSize: 24.0,
                  subtitle: "Ready for revision!",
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
        body: const SavedScreenBody(),
      ),
    );
  }
}
