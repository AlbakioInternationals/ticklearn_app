import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/features/user/quiz/data/questions_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quick_test/data/quick_test_local_data_source.dart';
import 'package:ticklearn_app/features/user/quick_test/data/quick_test_repository.dart';

// Models
class QuickTestQuestion {
  final int id;
  final String questionText;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctOption;

  QuickTestQuestion({
    required this.id,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctOption,
  });

  factory QuickTestQuestion.fromJson(Map<String, dynamic> json) {
    return QuickTestQuestion(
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

class QuickTestAnswer {
  final int questionId;
  final String questionText;
  final String? selectedOption;
  final String correctOption;
  final bool isCorrect;

  QuickTestAnswer({
    required this.questionId,
    required this.questionText,
    required this.selectedOption,
    required this.correctOption,
    required this.isCorrect,
  });
}

// State
class QuickTestState {
  final List<QuickTestQuestion> questions;
  final bool isLoading;
  final String? error;

  QuickTestState({
    this.questions = const [],
    this.isLoading = false,
    this.error,
  });

  QuickTestState copyWith({
    List<QuickTestQuestion>? questions,
    bool? isLoading,
    String? error,
  }) {
    return QuickTestState(
      questions: questions ?? this.questions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Controller
class QuickTestController extends StateNotifier<QuickTestState> {
  QuickTestController(this._repository) : super(QuickTestState());

  final QuickTestRepository _repository;

  Future<void> fetchQuestions(List<int> topicIds) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final questionsRaw = await _repository.fetchQuestions(topicIds: topicIds);
      final questions = questionsRaw
          .map((q) => QuickTestQuestion.fromJson(q))
          .take(10)
          .toList();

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
final quickTestLocalDataSourceProvider = Provider<QuickTestLocalDataSource>((ref) {
  return QuickTestLocalDataSource();
});

final quickTestRepositoryProvider = Provider<QuickTestRepository>((ref) {
  final dio = ref.read(dioProvider);
  final questionsRemote = QuestionsRemoteDataSource(dio);
  final local = ref.read(quickTestLocalDataSourceProvider);
  final isOnline = ref.watch(isOnlineProvider);

  return QuickTestRepository(
    remoteDataSource: questionsRemote,
    localDataSource: local,
    isOnline: isOnline,
  );
});

final quickTestControllerProvider =
    StateNotifierProvider<QuickTestController, QuickTestState>((ref) {
  final repository = ref.read(quickTestRepositoryProvider);
  return QuickTestController(repository);
});
