import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/features/user/quiz/data/questions_remote_data_source.dart';
import 'package:ticklearn_app/features/user/mcq_viewer/data/mcq_viewer_local_data_source.dart';
import 'package:ticklearn_app/features/user/mcq_viewer/data/mcq_viewer_repository.dart';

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

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as int? ?? 0,
      questionText: json['questionText'] as String? ?? json['question'] as String? ?? '',
      optionA: json['optionA'] as String? ?? '',
      optionB: json['optionB'] as String? ?? '',
      optionC: json['optionC'] as String? ?? '',
      optionD: json['optionD'] as String? ?? '',
      correctOption: json['correctOption'] as String? ?? 'A',
    );
  }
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

// State
class MCQViewerState {
  final List<Question> questions;
  final bool isLoading;
  final String? error;

  MCQViewerState({
    this.questions = const [],
    this.isLoading = false,
    this.error,
  });

  MCQViewerState copyWith({
    List<Question>? questions,
    bool? isLoading,
    String? error,
  }) {
    return MCQViewerState(
      questions: questions ?? this.questions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Controller
class MCQViewerController extends StateNotifier<MCQViewerState> {
  MCQViewerController(this._repository) : super(MCQViewerState());

  final MCQViewerRepository _repository;

  Future<void> fetchQuestionsByTopics(List<int> topicIds) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final questionsRaw = await _repository.fetchQuestionsByTopics(topicIds: topicIds);
      final questions = questionsRaw.map((q) => Question.fromJson(q)).toList();

      state = state.copyWith(
        questions: questions,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load questions: ${e.toString()}',
      );
    }
  }

  Future<void> fetchQuestionsByChapter(int chapterId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final questionsRaw = await _repository.fetchQuestionsByChapter(chapterId: chapterId);
      final questions = questionsRaw.map((q) => Question.fromJson(q)).toList();

      state = state.copyWith(
        questions: questions,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load questions: ${e.toString()}',
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final mcqViewerLocalDataSourceProvider = Provider<MCQViewerLocalDataSource>((ref) {
  return MCQViewerLocalDataSource();
});

final mcqViewerRepositoryProvider = Provider<MCQViewerRepository>((ref) {
  final dio = ref.read(dioProvider);
  final questionsRemote = QuestionsRemoteDataSource(dio);
  final local = ref.read(mcqViewerLocalDataSourceProvider);
  final isOnline = ref.watch(isOnlineProvider);

  return MCQViewerRepository(
    remoteDataSource: questionsRemote,
    localDataSource: local,
    isOnline: isOnline,
  );
});

final mcqViewerControllerProvider =
    StateNotifierProvider<MCQViewerController, MCQViewerState>((ref) {
  final repository = ref.read(mcqViewerRepositoryProvider);
  return MCQViewerController(repository);
});
