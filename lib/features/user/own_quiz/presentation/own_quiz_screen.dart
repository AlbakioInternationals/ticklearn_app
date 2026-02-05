import 'package:flutter/material.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/features/user/own_quiz/presentation/widgets/body.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';

class OwnQuizScreen extends StatelessWidget {
  const OwnQuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint("Build OwnQuizScreen Screen");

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
                  leading: ImageIcon(
                    AssetImage('assets/images/own_quiz.png'),
                    size: 36,
                    color: AppColors.primary,
                  ),
                  title: "Make Your Own Quiz",
                  titleFontSize: 24.0,
                  subtitle: "Test yourself!",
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
        body: OwnQuizScreenBody(),
      ),
    );
  }
}
