import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ticklearn_app/features/user/quiz/data/quiz_providers.dart';

class MCQViewerScreenBody extends ConsumerStatefulWidget {
  final List<int> topicIds;
  final String subject;
  final int subjectId;
  final int mcqs;
  final int shortQs;
  final int longQs;
  final bool auto;
  final String time;
  final int? chapterId;
  final String? chapterName;

  const MCQViewerScreenBody({
    super.key,
    required this.topicIds,
    required this.subject,
    required this.subjectId,
    required this.mcqs,
    required this.shortQs,
    required this.longQs,
    required this.auto,
    required this.time,
    this.chapterId,
    this.chapterName,
  });

  @override
  ConsumerState<MCQViewerScreenBody> createState() => _MCQViewerScreenBodyState();
}

class _MCQViewerScreenBodyState extends ConsumerState<MCQViewerScreenBody> {
  List<Question> questions = [];
  List<Answer> answers = [];
  int currentIndex = 0;
  String? selectedOption;
  int timeLeft = 0;
  Timer? timer;
  bool isLoading = true;

  final List<Color> bgColors = [
    const Color(0xFF2f7a4b),
    const Color(0xFF1e5b8c),
    const Color(0xFF834b98),
    const Color(0xFFd97f3a),
    const Color(0xFF1e7a7a),
    const Color(0xFF7a4b4b),
  ];

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchQuestions() async {
    setState(() => isLoading = true);

    try {
      // Fetch questions from API
      final dataSource = ref.read(questionsDataSourceProvider);
      
      // Check if we're fetching by chapter or topics
      final List<Map<String, dynamic>> questionsRaw;
      if (widget.chapterId != null && widget.chapterId! > 0) {
        // Fetch by chapter
        questionsRaw = await dataSource.fetchMCQsByChapter(chapterId: widget.chapterId!);
      } else {
        // Fetch by topics
        questionsRaw = await dataSource.fetchMCQsByTopics(topicIds: widget.topicIds);
      }

      // Map response to Question objects
      questions = questionsRaw.map((q) {
        final id = q['id'] as int? ?? 0;
        final questionText = q['questionText'] as String? ?? q['question'] as String? ?? '';
        final optionA = q['optionA'] as String? ?? '';
        final optionB = q['optionB'] as String? ?? '';
        final optionC = q['optionC'] as String? ?? '';
        final optionD = q['optionD'] as String? ?? '';
        final correctOption = q['correctOption'] as String? ?? 'A';
        return Question(
          id: id,
          questionText: questionText,
          optionA: optionA,
          optionB: optionB,
          optionC: optionC,
          optionD: optionD,
          correctOption: correctOption,
        );
      }).toList();

      // Limit to requested number of MCQs
      if (questions.length > widget.mcqs) {
        questions = questions.take(widget.mcqs).toList();
      }

      // Set timer (minutes to seconds)
      timeLeft = int.parse(widget.time) * 60;

      // Start countdown
      timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (timeLeft <= 0) {
          timer.cancel();
          _finishQuiz();
        } else {
          setState(() => timeLeft--);
        }
      });
    } catch (e) {
      debugPrint('Error fetching questions: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load questions: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _handleNext() {
    final question = questions[currentIndex];
    final answer = Answer(
      questionId: question.id,
      questionText: question.questionText,
      selectedOption: selectedOption,
      correctOption: question.correctOption,
      isCorrect: selectedOption == question.correctOption,
      optionA: question.optionA,
      optionB: question.optionB,
      optionC: question.optionC,
      optionD: question.optionD,
    );

    setState(() {
      answers.add(answer);
      if (currentIndex < questions.length - 1) {
        currentIndex++;
        selectedOption = null;
      } else {
        _finishQuiz();
      }
    });
  }

  void _finishQuiz() {
    timer?.cancel();

    final totalTime = int.parse(widget.time) * 60;
    final timeTaken = _formatTime(totalTime - timeLeft);
    final score = answers.where((a) => a.isCorrect).length;

    context.pushReplacement(
      '/u/quizResult',
      extra: {
        'answers': answers,
        'score': score,
        'totalQuestions': questions.length,
        'timeTaken': timeTaken,
        'subjectName': widget.subject,
      },
    );
  }

  String _formatTime(int seconds) {
    final min = seconds ~/ 60;
    final sec = (seconds % 60).toString().padLeft(2, '0');
    return '$min:$sec';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (questions.isEmpty) {
      return const Center(
        child: Text('No questions available'),
      );
    }

    final question = questions[currentIndex];
    final bgColor = bgColors[currentIndex % bgColors.length];
    final totalTime = int.parse(widget.time) * 60;
    final progress = timeLeft / totalTime;

    return WillPopScope(
      onWillPop: () async {
        final result = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit Quiz?'),
            content: const Text('Your progress will be lost. Are you sure?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Exit'),
              ),
            ],
          ),
        );
        return result ?? false;
      },
      child: Container(
        color: bgColor,
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 20,
          left: 20,
          right: 20,
          bottom: 20,
        ),
        child: Column(
          children: [
            // Title
            const Text(
              'CHAPTER MCQ TEST',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Timer
            Text(
              _formatTime(timeLeft),
              style: const TextStyle(
                fontSize: 20,
                color: Colors.white,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 8),

            // Progress Bar
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFf0fdf4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Question Card
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question Text
                    Text(
                      '${currentIndex + 1}. ${question.questionText}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Options
                    ..._buildOptions(question),
                  ],
                ),
              ),
            ),

            // Next Button
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedOption != null ? _handleNext : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  disabledBackgroundColor: Colors.white.withOpacity(0.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                ),
                child: Text(
                  currentIndex == questions.length - 1 ? 'FINISH' : 'NEXT',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1e7a7a),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildOptions(Question question) {
    final options = [
      {'key': 'A', 'text': question.optionA},
      {'key': 'B', 'text': question.optionB},
      {'key': 'C', 'text': question.optionC},
      {'key': 'D', 'text': question.optionD},
    ];

    return options.map((option) {
      final key = option['key']!;
      final text = option['text']!;
      final isSelected = selectedOption == key;

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: () => setState(() => selectedOption = key),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFf0fdf4) : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$key. $text',
              style: TextStyle(
                fontSize: 16,
                color: isSelected ? const Color(0xFF1e7a7a) : const Color(0xFF333333),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }
}

// Models
class Question {
  final int id;
  final String questionText;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption;

  Question({
    required this.id,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
  });
}

class Answer {
  final int questionId;
  final String questionText;
  final String? selectedOption;
  final String correctOption;
  final bool isCorrect;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;

  Answer({
    required this.questionId,
    required this.questionText,
    required this.selectedOption,
    required this.correctOption,
    required this.isCorrect,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
  });
}
