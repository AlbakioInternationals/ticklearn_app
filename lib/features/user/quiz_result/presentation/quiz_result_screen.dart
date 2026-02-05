import 'package:flutter/material.dart';
import 'package:ticklearn_app/features/user/quiz_result/presentation/widgets/body.dart';

class QuizResultScreen extends StatelessWidget {
  final List answers;
  final int score;
  final int totalQuestions;
  final String timeTaken;
  final String subjectName;

  const QuizResultScreen({
    super.key,
    required this.answers,
    required this.score,
    required this.totalQuestions,
    required this.timeTaken,
    required this.subjectName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: QuizResultScreenBody(
        answers: answers,
        score: score,
        totalQuestions: totalQuestions,
        timeTaken: timeTaken,
        subjectName: subjectName,
      ),
    );
  }
}
