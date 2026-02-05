import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart' as vp;
import 'package:chewie/chewie.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';

// Video model
class VideoItem {
  final int id;
  final String name;
  final String? youTubeLink;
  final String? videoUrl;
  final String? chapterName;

  VideoItem({
    required this.id,
    required this.name,
    this.youTubeLink,
    this.videoUrl,
    this.chapterName,
  });

  factory VideoItem.fromJson(Map<String, dynamic> json) {
    return VideoItem(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      youTubeLink: json['youTubeLink'] as String? ?? json['youtubeLink'] as String? ?? json['youtubeUrl'] as String?,
      videoUrl: json['videoUrl'] as String? ?? json['video_url'] as String? ?? json['VideoUrl'] as String?,
      chapterName: json['chapterName'] as String? ?? json['chapter_name'] as String?,
    );
  }
}

class VideoPlayerScreenBody extends ConsumerStatefulWidget {
  final int chapterId;
  final String chapterName;
  final String? videoUrl;

  const VideoPlayerScreenBody({
    super.key,
    required this.chapterId,
    required this.chapterName,
    this.videoUrl,
  });

  @override
  ConsumerState<VideoPlayerScreenBody> createState() => _VideoPlayerScreenBodyState();
}

class _VideoPlayerScreenBodyState extends ConsumerState<VideoPlayerScreenBody> {
  List<VideoItem> videos = [];
  VideoItem? selectedVideo;
  YoutubePlayerController? _youtubeController;
  vp.VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool isLoading = true;
  String? errorMessage;
  bool isYouTubeVideo = false;

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _fetchVideos() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get(
        VideosEndpoints.getVideosByChapter(widget.chapterId),
      );

      final data = response.data;
      print('Video API response type: ${data.runtimeType}');

      List videosData;

      // Parse response - videos can be in data field or direct array
      if (data is Map && data['data'] is List) {
        videosData = data['data'];
      } else if (data is List) {
        videosData = data;
      } else if (data is Map) {
        print('Response keys: ${data.keys}');
        throw Exception('Unexpected response format. Keys: ${data.keys}');
      } else {
        throw Exception('Invalid response type: ${data.runtimeType}');
      }

      // Convert to VideoItem
      final fetchedVideos = videosData
          .map((video) => VideoItem.fromJson(video))
          .toList();

      print('✅ Fetched ${fetchedVideos.length} videos');

      // Log first video details for debugging
      if (fetchedVideos.isNotEmpty) {
        final first = fetchedVideos[0];
        print('First video: ${first.name}');
        print('  - YouTube: ${first.youTubeLink}');
        print('  - VideoUrl: ${first.videoUrl}');
      }

      setState(() {
        videos = fetchedVideos;
        if (fetchedVideos.isNotEmpty) {
          selectedVideo = fetchedVideos[0];
          _initializePlayer(fetchedVideos[0]);
        }
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load videos: ${e.toString()}';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _initializePlayer(VideoItem video) {
    // Dispose old controllers
    _youtubeController?.dispose();
    _chewieController?.dispose();
    _videoPlayerController?.dispose();

    String? videoSource = video.youTubeLink ?? video.videoUrl;

    if (videoSource == null || videoSource.isEmpty) {
      setState(() {
        errorMessage = 'No video URL available';
        _youtubeController = null;
        _chewieController = null;
        isYouTubeVideo = false;
      });
      return;
    }

    try {
      // Check if it's a YouTube video
      final videoId = YoutubePlayer.convertUrlToId(videoSource);

      if (videoId != null) {
        // YouTube video
        _youtubeController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(
            autoPlay: true,
            mute: false,
            enableCaption: true,
            controlsVisibleAtStart: true,
          ),
        );

        setState(() {
          errorMessage = null;
          isYouTubeVideo = true;
          _chewieController = null;
        });
      } else {
        // Self-hosted video
        _initializeSelfHostedVideo(videoSource);
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load video: ${e.toString()}';
        _youtubeController = null;
        _chewieController = null;
        isYouTubeVideo = false;
      });
    }
  }

  Future<void> _initializeSelfHostedVideo(String videoUrl) async {
    try {
      // Create video player controller for self-hosted video
      _videoPlayerController = vp.VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
      );

      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        aspectRatio: 16 / 9,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: const Color(0xFF96BB50),
          handleColor: const Color(0xFF96BB50),
          bufferedColor: Colors.grey[300]!,
          backgroundColor: Colors.grey[600]!,
        ),
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              errorMessage,
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      );

      setState(() {
        errorMessage = null;
        isYouTubeVideo = false;
        _youtubeController = null;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load self-hosted video: ${e.toString()}';
        _chewieController = null;
        _videoPlayerController = null;
        isYouTubeVideo = false;
      });
    }
  }

  void _selectVideo(VideoItem video) {
    setState(() {
      selectedVideo = video;
    });
    _initializePlayer(video);
  }

  void _handleQuickTest() {
    if (selectedVideo == null) return;

    context.push('/u/quickTest', extra: {
      'topicId': selectedVideo!.id,
      'topicName': selectedVideo!.name,
      'selectedTopics': [selectedVideo!.id],
    });
  }

  Widget _buildVideoPlayer() {
    if (isYouTubeVideo && _youtubeController != null) {
      return YoutubePlayer(
        controller: _youtubeController!,
        showVideoProgressIndicator: true,
        progressIndicatorColor: const Color(0xFF96BB50),
        progressColors: const ProgressBarColors(
          playedColor: Color(0xFF96BB50),
          handleColor: Color(0xFF96BB50),
        ),
      );
    } else if (!isYouTubeVideo && _chewieController != null) {
      return Chewie(controller: _chewieController!);
    } else {
      // No video available - show placeholder
      return Container(
        color: Colors.grey[900],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.ondemand_video_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No video available for this topic',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null && videos.isEmpty
                ? _buildErrorWidget()
                : _buildVideoContent(size),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              errorMessage ?? 'Failed to load videos',
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF96BB50),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoContent(Size size) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => context.pop(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  selectedVideo?.chapterName ?? widget.chapterName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Unit text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'unit: ${widget.chapterId}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(height: 4),

                // Video title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    selectedVideo?.name ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Main video player
                Container(
                  width: size.width - 32,
                  height: (size.width - 32) * 9 / 16,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.black,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildVideoPlayer(),
                  ),
                ),
                const SizedBox(height: 12),

                // Quick Test Button
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: ElevatedButton(
                      onPressed: _handleQuickTest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFACC15),
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: const Text(
                        'QUICK TEST',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Next label
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Horizontal playlist
                SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: videos.length,
                    itemBuilder: (context, index) {
                      final video = videos[index];
                      final isActive = selectedVideo?.id == video.id;

                      return GestureDetector(
                        onTap: () => _selectVideo(video),
                        child: Container(
                          width: 150,
                          margin: const EdgeInsets.only(right: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Thumbnail
                              Container(
                                width: 150,
                                height: 84,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: isActive
                                      ? Border.all(
                                          color: const Color(0xFFFACC15),
                                          width: 2,
                                        )
                                      : null,
                                  color: Colors.grey[300],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: _buildThumbnail(video),
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Title
                              Text(
                                video.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnail(VideoItem video) {
    String? videoSource = video.youTubeLink ?? video.videoUrl;

    if (videoSource == null || videoSource.isEmpty) {
      return Container(
        color: Colors.grey[400],
        child: const Center(
          child: Icon(Icons.videocam_off, color: Colors.white54),
        ),
      );
    }

    final videoId = YoutubePlayer.convertUrlToId(videoSource);

    if (videoId != null) {
      // YouTube thumbnail
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://img.youtube.com/vi/$videoId/mqdefault.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[400],
                child: const Icon(Icons.play_circle_outline,
                    size: 40, color: Colors.white70),
              );
            },
          ),
          // Duration overlay (placeholder)
          Positioned(
            bottom: 4,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '7:40',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Self-hosted video thumbnail - just show play icon
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: Colors.grey[800],
          child: const Center(
            child: Icon(Icons.play_circle_outline, size: 40, color: Colors.white70),
          ),
        ),
        // Duration overlay (placeholder)
        Positioned(
          bottom: 4,
          right: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '7:40',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
