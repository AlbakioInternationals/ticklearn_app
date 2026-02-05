import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ticklearn_app/app/constants/app_urls.dart';
import 'package:ticklearn_app/features/user/quiz/data/quiz_providers.dart';

class ChaptersScreenBody extends ConsumerStatefulWidget {
  final int subjectId;
  final String subjectName;
  final String? logoUrl;
  final Color? subjectColor;

  const ChaptersScreenBody({
    super.key,
    required this.subjectId,
    required this.subjectName,
    this.logoUrl,
    this.subjectColor,
  });

  @override
  ConsumerState<ChaptersScreenBody> createState() => _ChaptersScreenBodyState();
}

class _ChaptersScreenBodyState extends ConsumerState<ChaptersScreenBody> {
  List<ChapterItem> chapters = [];
  bool isLoading = true;
  String searchQuery = '';

  final List<Color> chapterColors = [
    const Color(0xFFF6ADC9), // Pink
    const Color(0xFFB8D8AA), // Light Green
    const Color(0xFFFFD93B), // Yellow
    const Color(0xFFCAC9E5), // Lavender
    const Color(0xFFB1DFE2), // Cyan
    const Color(0xFFFBCEDD), // Pink variant
    const Color(0xFFFFE5B4), // Light Orange
    const Color(0xFFC8E8E7), // Teal
  ];

  @override
  void initState() {
    super.initState();
    _fetchChapters();
  }

  Future<void> _fetchChapters() async {
    setState(() => isLoading = true);

    try {
      // Fetch chapters from API
      final dataSource = ref.read(chaptersDataSourceProvider);
      final chaptersRaw = await dataSource.fetchChaptersBySubject(subjectId: widget.subjectId);

      // Map response to ChapterItem objects
      final fetchedChapters = chaptersRaw.map((ch) {
        final id = ch['id'] as int? ?? 0;
        final name = ch['name'] as String? ?? '';
        final rawLogoUrl = ch['logoUrl'] as String?;
        final rawVideoUrl = ch['videoUrl'] as String? ?? ch['video_url'] as String?;

        // Resolve logo URL (same logic as React Native app)
        String? fullLogoUrl;
        if (rawLogoUrl != null && rawLogoUrl.isNotEmpty) {
          if (rawLogoUrl.startsWith('http://') || rawLogoUrl.startsWith('https://')) {
            fullLogoUrl = rawLogoUrl;
          } else {
            final separator = rawLogoUrl.startsWith('/') ? '' : '/';
            fullLogoUrl = '${AppUrls.assetsBase}$separator$rawLogoUrl';
          }
        }

        return ChapterItem(
          id: id,
          name: name,
          logoUrl: fullLogoUrl,
          videoUrl: rawVideoUrl,
        );
      }).toList();

      setState(() {
        chapters = fetchedChapters;
      });
    } catch (e) {
      debugPrint('Error fetching chapters: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load chapters: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  List<ChapterItem> get filteredChapters {
    if (searchQuery.isEmpty) return chapters;
    return chapters.where((ch) =>
      ch.name.toLowerCase().contains(searchQuery.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Search Box
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: const Color(0xFFE0E0E0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 1,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: TextField(
                onChanged: (value) => setState(() => searchQuery = value),
                decoration: const InputDecoration(
                  hintText: 'Search chapters...',
                  hintStyle: TextStyle(color: Color(0xFFA0A0A0)),
                  prefixIcon: Icon(Icons.search, color: Color(0xFFAAAAAA)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),

          // Chapters Grid
          Expanded(
            child: filteredChapters.isEmpty
                ? Center(
                    child: Text(
                      chapters.isEmpty
                        ? 'No chapters available for ${widget.subjectName}'
                        : 'No chapters found matching "$searchQuery"',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF666666),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: filteredChapters.length,
                    itemBuilder: (context, index) {
                      final chapter = filteredChapters[index];
                      final color = chapterColors[index % chapterColors.length];

                      return SwipeableChapterCard(
                        chapter: chapter,
                        color: color,
                        onVideoTap: () {
                          context.push(
                            '/u/videoPlayer',
                            extra: {
                              'chapterId': chapter.id,
                              'chapterName': chapter.name,
                              'videoUrl': chapter.videoUrl,
                            },
                          );
                        },
                        onQuizTap: () {
                          // Navigate to Quick Test for this chapter
                          context.push(
                            '/u/quickTest',
                            extra: {
                              'topicId': null, // No specific topic
                              'topicName': chapter.name,
                              'selectedTopics': <int>[], // Will fetch all topics from this chapter
                              'chapterId': chapter.id,
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// Swipeable Chapter Card with Video/Quiz modes
class SwipeableChapterCard extends StatefulWidget {
  final ChapterItem chapter;
  final Color color;
  final VoidCallback onVideoTap;
  final VoidCallback onQuizTap;

  const SwipeableChapterCard({
    super.key,
    required this.chapter,
    required this.color,
    required this.onVideoTap,
    required this.onQuizTap,
  });

  @override
  State<SwipeableChapterCard> createState() => _SwipeableChapterCardState();
}

class _SwipeableChapterCardState extends State<SwipeableChapterCard> {
  int currentMode = 0; // 0 = Video, 1 = Quiz

  @override
  Widget build(BuildContext context) {
    final darkerColor = _darkenColor(widget.color, 0.15);

    return GestureDetector(
      onTap: () {
        // Tap to switch mode
        setState(() {
          currentMode = currentMode == 0 ? 1 : 0;
        });
      },
      onHorizontalDragEnd: (details) {
        // Swipe to switch mode
        if (details.primaryVelocity! > 0) {
          // Swipe right
          setState(() => currentMode = 0);
        } else if (details.primaryVelocity! < 0) {
          // Swipe left
          setState(() => currentMode = 1);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            bottom: BorderSide(
              color: darkerColor,
              width: 4,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Image or Icon
            widget.chapter.logoUrl != null && widget.chapter.logoUrl!.isNotEmpty
              ? Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Image.network(
                    widget.chapter.logoUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        currentMode == 0 ? Icons.play_circle_outline : Icons.quiz_outlined,
                        size: 36,
                        color: darkerColor,
                      );
                    },
                  ),
                )
              : Icon(
                  currentMode == 0 ? Icons.play_circle_outline : Icons.quiz_outlined,
                  size: 48,
                  color: darkerColor,
                ),
            const SizedBox(height: 12),

            // Chapter Name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                widget.chapter.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: darkerColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),

            // Mode Label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: darkerColor.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                currentMode == 0 ? 'Videos' : 'Quiz',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: darkerColor,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Tap to Open Button
            ElevatedButton(
              onPressed: currentMode == 0 ? widget.onVideoTap : widget.onQuizTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: darkerColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              ),
              child: const Text(
                'Open',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

// Models
class ChapterItem {
  final int id;
  final String name;
  final String? logoUrl;
  final String? videoUrl;

  ChapterItem({
    required this.id,
    required this.name,
    this.logoUrl,
    this.videoUrl,
  });
}
