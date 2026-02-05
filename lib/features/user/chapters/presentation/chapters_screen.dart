import 'package:flutter/material.dart';
import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/features/user/chapters/presentation/widgets/body.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';

class ChaptersScreen extends StatelessWidget {
  final int subjectId;
  final String subjectName;
  final String? logoUrl;
  final Color? subjectColor;

  const ChaptersScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
    this.logoUrl,
    this.subjectColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              floating: true,
              snap: true,
              pinned: false,
              surfaceTintColor: Colors.transparent,
              expandedHeight: 130,
              flexibleSpace: FlexibleSpaceBar(
                background: TickLearnAppBar(
                  leading: const Icon(
                    Icons.school,
                    size: 36,
                    color: AppColors.primary,
                  ),
                  title: subjectName,
                  titleFontSize: 24.0,
                  subtitle: "Chapters",
                  subtitleFontSize: 18.0,
                  actionAsset: 'assets/images/logo_icon.png',
                  actionAssetHeight: 130,
                  height: 130,
                  background: AppColors.ticklearnAppBar,
                ),
              ),
            ),
          ];
        },
        body: ChaptersScreenBody(
          subjectId: subjectId,
          subjectName: subjectName,
          logoUrl: logoUrl,
          subjectColor: subjectColor,
        ),
      ),
    );
  }
}
