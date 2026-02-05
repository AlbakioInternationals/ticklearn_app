import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/features/user/quiz_result/data/quiz_result_local_data_source.dart';
import 'package:ticklearn_app/features/user/quiz_result/data/quiz_result_repository.dart';

// Models
class QuizAnswer {
  final String questionText;
  final String? selectedOption;
  final String correctOption;
  final bool isCorrect;

  QuizAnswer({
    required this.questionText,
    required this.selectedOption,
    required this.correctOption,
    required this.isCorrect,
  });

  factory QuizAnswer.fromJson(Map<String, dynamic> json) {
    return QuizAnswer(
      questionText: json['questionText'] as String? ?? '',
      selectedOption: json['selectedOption'] as String?,
      correctOption: json['correctOption'] as String? ?? '',
      isCorrect: json['isCorrect'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionText': questionText,
      'selectedOption': selectedOption,
      'correctOption': correctOption,
      'isCorrect': isCorrect,
    };
  }
}

// State
class QuizResultState {
  final List<QuizAnswer> answers;
  final int score;
  final int totalQuestions;
  final String timeTaken;
  final String subjectName;
  final bool isSaving;
  final String? error;

  QuizResultState({
    this.answers = const [],
    this.score = 0,
    this.totalQuestions = 0,
    this.timeTaken = '0',
    this.subjectName = '',
    this.isSaving = false,
    this.error,
  });

  QuizResultState copyWith({
    List<QuizAnswer>? answers,
    int? score,
    int? totalQuestions,
    String? timeTaken,
    String? subjectName,
    bool? isSaving,
    String? error,
  }) {
    return QuizResultState(
      answers: answers ?? this.answers,
      score: score ?? this.score,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      timeTaken: timeTaken ?? this.timeTaken,
      subjectName: subjectName ?? this.subjectName,
      isSaving: isSaving ?? this.isSaving,
      error: error,
    );
  }
}

// Controller
class QuizResultController extends StateNotifier<QuizResultState> {
  QuizResultController(this._repository) : super(QuizResultState());

  final QuizResultRepository _repository;

  void setResults({
    required List answers,
    required int score,
    required int totalQuestions,
    required String timeTaken,
    required String subjectName,
  }) {
    final quizAnswers = answers.map((a) {
      if (a is Map<String, dynamic>) {
        return QuizAnswer.fromJson(a);
      } else if (a is QuizAnswer) {
        return a;
      }
      return QuizAnswer(
        questionText: 'Unknown',
        selectedOption: null,
        correctOption: 'Unknown',
        isCorrect: false,
      );
    }).toList();

    state = state.copyWith(
      answers: quizAnswers,
      score: score,
      totalQuestions: totalQuestions,
      timeTaken: timeTaken,
      subjectName: subjectName,
    );
  }

  Future<void> saveResult(String quizId) async {
    state = state.copyWith(isSaving: true, error: null);

    try {
      final resultData = {
        'quizId': quizId,
        'score': state.score,
        'totalQuestions': state.totalQuestions,
        'timeTaken': state.timeTaken,
        'subjectName': state.subjectName,
        'answers': state.answers.map((a) => a.toJson()).toList(),
        'timestamp': DateTime.now().toIso8601String(),
      };

      await _repository.saveResult(quizId, resultData);
      state = state.copyWith(isSaving: false);
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to save result: ${e.toString()}',
      );
    }
  }
}

// Providers
final quizResultLocalDataSourceProvider = Provider<QuizResultLocalDataSource>((ref) {
  return QuizResultLocalDataSource();
});

final quizResultRepositoryProvider = Provider<QuizResultRepository>((ref) {
  final local = ref.read(quizResultLocalDataSourceProvider);
  return QuizResultRepository(localDataSource: local);
});

final quizResultControllerProvider =
    StateNotifierProvider<QuizResultController, QuizResultState>((ref) {
  final repository = ref.read(quizResultRepositoryProvider);
  return QuizResultController(repository);
});
