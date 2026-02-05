import 'package:flutter/material.dart';
import 'package:ticklearn_app/app/constants/colors.dart';
import 'package:ticklearn_app/features/user/topic_select/presentation/widgets/body.dart';
import 'package:ticklearn_app/widgets/ticklearn_app_bar.dart';

class TopicSelectScreen extends StatelessWidget {
  final List<int> chapterIds;
  final String subjectName;
  final Color subjectColor;
  final int subjectId;

  const TopicSelectScreen({
    super.key,
    required this.chapterIds,
    required this.subjectName,
    required this.subjectColor,
    required this.subjectId,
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
                  leading: const ImageIcon(
                    AssetImage('assets/images/own_quiz.png'),
                    size: 36,
                    color: AppColors.primary,
                  ),
                  title: "MAKE YOUR OWN\nQUIZ",
                  titleFontSize: 24.0,
                  subtitle: "Select Topics",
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
        body: TopicSelectScreenBody(
          chapterIds: chapterIds,
          subjectName: subjectName,
          subjectColor: subjectColor,
          subjectId: subjectId,
        ),
      ),
    );
  }
}
