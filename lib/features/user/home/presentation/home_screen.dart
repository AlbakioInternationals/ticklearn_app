import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';
import 'package:ticklearn_app/features/user/home/presentation/widgets/drawer.dart';
import 'package:ticklearn_app/features/user/home/presentation/widgets/body.dart';

class UserHomeScreen extends StatelessWidget {
  UserHomeScreen({super.key, required this.classId});
  final int classId;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    debugPrint("Build the User Home Screen");
    return Scaffold(
      key: _scaffoldKey,

      drawer: const HomeDrawer(),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              automaticallyImplyLeading:
                  false, // prevents Flutter from adding its own menu icon
              floating: true,
              snap: true,
              pinned: false,
              expandedHeight: 130,
              surfaceTintColor: Colors.transparent,
              backgroundColor: Colors.transparent,

              flexibleSpace: FlexibleSpaceBar(
                background: Consumer(
                  builder: (context, ref, _) {
                    final user = ref.watch(currentUserProvider);

                    final String name =
                        (user?.username != null &&
                            user!.username.trim().isNotEmpty)
                        ? user.username.trim().contains('@')
                              ? 'User'
                              : user.username.trim()
                        : 'User';
                    return TickLearnAppBar(
                      leadingActionIcon: Icons.menu_sharp,

                      // OPEN DRAWER VIA KEY (works always)
                      onLeadingActionTap: () =>
                          _scaffoldKey.currentState?.openDrawer(),

                      title: "Hello, $name",
                      titleFontSize: 22.0,
                      subtitle: "Nice to see you!",
                      subtitleFontSize: 18.0,
                      // subtitle: "Nice to see you again!",
                      actionAsset: "assets/images/logo_icon.png",
                      actionAssetHeight: 130,
                      height: 130,
                      background: AppColors.ticklearnAppBar,
                    );
                  },
                ),
              ),
            ),
          ];
        },
        body: HomeBody(classId: classId),
      ),
    );
  }
}
