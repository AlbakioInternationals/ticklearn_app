import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ticklearn_app/features/user/topic_select/application/topic_select_controller.dart';

class TopicSelectScreenBody extends ConsumerStatefulWidget {
  final List<int> chapterIds;
  final String subjectName;
  final Color subjectColor;
  final int subjectId;

  const TopicSelectScreenBody({
    super.key,
    required this.chapterIds,
    required this.subjectName,
    required this.subjectColor,
    required this.subjectId,
  });

  @override
  ConsumerState<TopicSelectScreenBody> createState() => _TopicSelectScreenBodyState();
}

class _TopicSelectScreenBodyState extends ConsumerState<TopicSelectScreenBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(topicSelectControllerProvider.notifier).fetchTopics(widget.chapterIds);
    });
  }

  Future<void> _handleNext() async {
    final controller = ref.read(topicSelectControllerProvider.notifier);
    final state = ref.read(topicSelectControllerProvider);

    if (state.selectedTopicIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one topic')),
      );
      return;
    }

    await controller.fetchQuestionCounts();

    final updatedState = ref.read(topicSelectControllerProvider);
    if (updatedState.error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(updatedState.error!)),
        );
        controller.clearError();
      }
      return;
    }

    if (updatedState.questionCounts != null && mounted) {
      _showQuizModal(updatedState.questionCounts!);
    }
  }

  void _showQuizModal(QuestionCounts questionCounts) {
    final state = ref.read(topicSelectControllerProvider);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuizConfigModal(
        availableMcqs: questionCounts.mcqs,
        availableShortQs: questionCounts.shortQs,
        onConfirm: (config) {
          Navigator.pop(context);
          context.push(
            '/u/mcqViewer',
            extra: {
              'topicIds': state.selectedTopicIds.toList(),
              'subject': widget.subjectName,
              'subjectId': widget.subjectId,
              'mcqs': config['mcqs'],
              'shortQs': config['shortQs'],
              'longQs': config['longQs'],
              'auto': config['auto'],
              'time': config['time'],
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(topicSelectControllerProvider);

    if (state.isLoadingTopics) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Oops!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD32F2F),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              state.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Color(0xFF333333)),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => context.pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        Container(
          color: const Color(0xFFF9F5F0),
          child: state.groupedTopics.isEmpty
              ? const Center(
                  child: Text(
                    'No topics available for the selected chapters.',
                    style: TextStyle(fontSize: 16, color: Color(0xFF555555)),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...state.groupedTopics.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 25),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF333333),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: entry.value.map((topic) {
                                  final isSelected = state.selectedTopicIds.contains(topic.id);
                                  return GestureDetector(
                                    onTap: () => ref
                                        .read(topicSelectControllerProvider.notifier)
                                        .toggleTopic(topic.id),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFFC8E6C9)
                                            : const Color(0xFFE0E0E0),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFFA5D6A7)
                                              : const Color(0xFFD0D0D0),
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        topic.name,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF424242),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 100), // Space for button
                    ],
                  ),
                ),
        ),
        if (state.groupedTopics.isNotEmpty)
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: SafeArea(
              child: ElevatedButton(
                onPressed: (state.isLoadingCounts || state.selectedTopicIds.isEmpty)
                    ? null
                    : _handleNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF96BB50),
                  disabledBackgroundColor: const Color(0xFFC5D8A4),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 3,
                ),
                child: state.isLoadingCounts
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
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
}

// Quiz Configuration Modal
class QuizConfigModal extends StatefulWidget {
  final int availableMcqs;
  final int availableShortQs;
  final Function(Map<String, dynamic>) onConfirm;

  const QuizConfigModal({
    super.key,
    required this.availableMcqs,
    required this.availableShortQs,
    required this.onConfirm,
  });

  @override
  State<QuizConfigModal> createState() => _QuizConfigModalState();
}

class _QuizConfigModalState extends State<QuizConfigModal> {
  int mcqs = 10;
  int shortQs = 0;
  int longQs = 0;
  bool auto = true;
  String time = '30';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quiz Configuration',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 20),

          // MCQs
          _buildCounterRow(
            'MCQs',
            mcqs,
            widget.availableMcqs,
            (value) => setState(() => mcqs = value),
          ),
          const SizedBox(height: 15),

          // Short Questions
          _buildCounterRow(
            'Short Questions',
            shortQs,
            widget.availableShortQs,
            (value) => setState(() => shortQs = value),
          ),
          const SizedBox(height: 15),

          // Long Questions
          _buildCounterRow(
            'Long Questions',
            longQs,
            10, // max long questions
            (value) => setState(() => longQs = value),
          ),
          const SizedBox(height: 20),

          // Auto submit
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Auto Submit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Switch(
                value: auto,
                onChanged: (value) => setState(() => auto = value),
                activeColor: const Color(0xFF96BB50),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Time limit
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Time Limit (minutes)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              DropdownButton<String>(
                value: time,
                items: ['15', '30', '45', '60'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => setState(() => time = value!),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Start Quiz Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onConfirm({
                  'mcqs': mcqs,
                  'shortQs': shortQs,
                  'longQs': longQs,
                  'auto': auto,
                  'time': time,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF96BB50),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'START QUIZ',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
        ],
      ),
    );
  }

  Widget _buildCounterRow(
    String label,
    int value,
    int max,
    Function(int) onChanged,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Row(
          children: [
            IconButton(
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
              color: const Color(0xFF96BB50),
            ),
            Container(
              width: 50,
              alignment: Alignment.center,
              child: Text(
                '$value',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add_circle_outline),
              color: const Color(0xFF96BB50),
            ),
          ],
        ),
      ],
    );
  }
}
