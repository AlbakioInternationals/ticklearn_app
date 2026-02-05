import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ticklearn_app/features/user/home/application/home_controller.dart';
import 'package:ticklearn_app/features/user/quiz/data/quiz_providers.dart';

class OwnQuizScreenBody extends ConsumerStatefulWidget {
  const OwnQuizScreenBody({super.key});

  @override
  ConsumerState<OwnQuizScreenBody> createState() => _OwnQuizScreenBodyState();
}

class _OwnQuizScreenBodyState extends ConsumerState<OwnQuizScreenBody> {
  List<Subject> subjects = [];
  List<Chapter> chapters = [];
  Subject? selectedSubject;
  Set<int> selectedChapterIds = {};
  bool isLoading = true;
  bool isLoadingChapters = false;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchSubjects();
  }

  Future<void> _fetchSubjects() async {
    setState(() => isLoading = true);
    try {
      // Get user info
      final classId = 1; // TODO: Get from user profile

      // Fetch subjects using home controller's load method
      final controller = ref.read(homeSubjectsControllerProvider(classId).notifier);
      await controller.load();

      // Now read the loaded state
      final homeState = ref.read(homeSubjectsControllerProvider(classId));
      final subjectsRaw = homeState.subjectsRaw;

      // Define color mapping for subjects
      const subjectColors = {
        'Physics': Color(0xFF4055A7),
        'Chemistry': Color(0xFFA2D4C5),
        'Biology': Color(0xFFD0B2D0),
        'Mathematics': Color(0xFFF0C8A4),
      };

      const fallbackColors = [
        Color(0xFF4055A7),
        Color(0xFFA2D4C5),
        Color(0xFFD0B2D0),
        Color(0xFFF0C8A4),
        Color(0xFFFFB347),
        Color(0xFF77DD77),
      ];

      subjects = subjectsRaw.map((s) {
        final name = s['name'] as String? ?? '';
        final id = s['id'] as int? ?? 0;
        final color = subjectColors[name] ?? fallbackColors[id % fallbackColors.length];
        final logoUrl = s['fullLogoUrl'] as String? ?? s['logoUrl'] as String?;
        return Subject(id: id, name: name, color: color, logoUrl: logoUrl);
      }).toList();

      if (subjects.isNotEmpty) {
        selectedSubject = subjects[0];
        _fetchChapters(subjects[0].id);
      }
    } catch (e) {
      debugPrint('Error fetching subjects: $e');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load subjects: $e')),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchChapters(int subjectId) async {
    setState(() {
      isLoadingChapters = true;
      chapters = [];
      selectedChapterIds.clear();
    });

    try {
      // Fetch chapters from API
      final dataSource = ref.read(chaptersDataSourceProvider);
      final chaptersRaw = await dataSource.fetchChaptersBySubject(subjectId: subjectId);

      // Define color palette for chapters
      const chapterColors = [
        Color(0xFFF6ADC9), Color(0xFFB8D8AA), Color(0xFFFFD93B),
        Color(0xFFCAC9E5), Color(0xFFB1DFE2), Color(0xFFFFDAB9),
        Color(0xFFB8F1CC), Color(0xFFA8E6CF), Color(0xFFDCEDC8),
        Color(0xFFC8E6C9), Color(0xFFB2DFDB), Color(0xFFE1BEE7),
        Color(0xFFCE93D8), Color(0xFFBA68C8), Color(0xFFD4A5D9),
        Color(0xFFE8DAEF), Color(0xFFFFE0B2), Color(0xFFFFCC80),
        Color(0xFFFFB74D), Color(0xFFFFF59D), Color(0xFFFFE082),
      ];

      chapters = chaptersRaw.asMap().entries.map((entry) {
        final index = entry.key;
        final ch = entry.value;
        final id = ch['id'] as int? ?? 0;
        final name = ch['name'] as String? ?? '';
        final color = chapterColors[index % chapterColors.length];
        return Chapter(id: id, name: name, color: color);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching chapters: $e');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load chapters: $e')),
        );
      }
    } finally {
      setState(() => isLoadingChapters = false);
    }
  }

  List<Chapter> get filteredChapters {
    if (searchQuery.isEmpty) return chapters;
    return chapters.where((ch) =>
      ch.name.toLowerCase().contains(searchQuery.toLowerCase())
    ).toList();
  }

  void _toggleChapter(int id) {
    setState(() {
      if (selectedChapterIds.contains(id)) {
        selectedChapterIds.remove(id);
      } else {
        selectedChapterIds.add(id);
      }
    });
  }

  void _goToTopicSelection() {
    if (selectedChapterIds.isEmpty) return;

    context.push(
      '/u/topicSelect',
      extra: {
        'chapterIds': selectedChapterIds.toList(),
        'subjectName': selectedSubject?.name ?? '',
        'subjectColor': selectedSubject?.color ?? Colors.grey,
        'subjectId': selectedSubject?.id ?? 0,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        Container(
          color: Colors.white,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Choose Subject Section
                      const Text(
                        'Choose Subject:',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Subjects Horizontal List
                      SizedBox(
                        height: 95,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: subjects.length,
                          itemBuilder: (context, index) {
                            final subject = subjects[index];
                            final isSelected = selectedSubject?.id == subject.id;

                            return GestureDetector(
                              onTap: () {
                                setState(() => selectedSubject = subject);
                                _fetchChapters(subject.id);
                              },
                              child: Container(
                                width: 64,
                                margin: const EdgeInsets.only(right: 18),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color: subject.color,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                            ? const Color(0xFF303E70)
                                            : Colors.transparent,
                                          width: 2.5,
                                        ),
                                      ),
                                      child: subject.logoUrl != null && subject.logoUrl!.isNotEmpty
                                        ? ClipOval(
                                            child: Image.network(
                                              subject.logoUrl!,
                                              width: 60,
                                              height: 60,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return Center(
                                                  child: Text(
                                                    subject.name[0],
                                                    style: TextStyle(
                                                      fontSize: 24,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white.withOpacity(isSelected ? 1.0 : 0.7),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          )
                                        : Center(
                                            child: Text(
                                              subject.name[0],
                                              style: TextStyle(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white.withOpacity(
                                                  isSelected ? 1.0 : 0.7
                                                ),
                                              ),
                                            ),
                                          ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      subject.name,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                        color: isSelected
                                          ? const Color(0xFF333333)
                                          : const Color(0xFF666666),
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 15),

                      // Choose Chapters Section
                      const Text(
                        'Choose chapters:',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Search Box
                      Container(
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
                      const SizedBox(height: 15),

                      // Chapters List
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: isLoadingChapters
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : filteredChapters.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  chapters.isEmpty
                                    ? 'No chapters available for ${selectedSubject?.name ?? "this subject"}.'
                                    : 'No chapters found matching "$searchQuery".',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filteredChapters.length,
                                itemBuilder: (context, index) {
                                  final chapter = filteredChapters[index];
                                  final isSelected = selectedChapterIds.contains(chapter.id);

                                  return GestureDetector(
                                    onTap: () => _toggleChapter(chapter.id),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: chapter.color,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isSelected
                                            ? _darkenColor(chapter.color, 0.30)
                                            : Colors.transparent,
                                          width: isSelected ? 2.5 : 0,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 1.5,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(0.05),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Center(
                                              child: Text(
                                                chapter.name[0],
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF424242),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              chapter.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14.5,
                                                color: Color(0xFF424242),
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 100), // Space for button
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Next Button
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: SafeArea(
            child: ElevatedButton(
              onPressed: selectedChapterIds.isEmpty ? null : _goToTopicSelection,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF96BB50),
                disabledBackgroundColor: const Color(0xFFC5D8A4),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 3,
              ),
              child: const Text(
                'NEXT',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _darkenColor(Color color, double percent) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness * (1 - percent)).clamp(0.0, 1.0)).toColor();
  }
}

// Models
class Subject {
  final int id;
  final String name;
  final Color color;
  final String? logoUrl;

  Subject({required this.id, required this.name, required this.color, this.logoUrl});
}

class Chapter {
  final int id;
  final String name;
  final Color color;

  Chapter({required this.id, required this.name, required this.color});
}
