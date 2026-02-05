import 'package:flutter/material.dart';
import 'package:ticklearn_app/features/user/video_player/presentation/widgets/body.dart';

class VideoPlayerScreen extends StatelessWidget {
  final int chapterId;
  final String chapterName;
  final String? videoUrl;

  const VideoPlayerScreen({
    super.key,
    required this.chapterId,
    required this.chapterName,
    this.videoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: VideoPlayerScreenBody(
        chapterId: chapterId,
        chapterName: chapterName,
        videoUrl: videoUrl,
      ),
    );
  }
}
