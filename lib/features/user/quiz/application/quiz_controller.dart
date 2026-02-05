import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/features/user/quiz/data/chapters_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/topics_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/questions_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/quiz_local_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/quiz_repository.dart';

// Models
class Chapter {
  final int id;
  final String name;
  final int subjectId;

  Chapter({
    required this.id,
    required this.name,
    required this.subjectId,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      subjectId: json['subjectId'] as int? ?? 0,
    );
  }
}

class Topic {
  final int id;
  final String name;
  final int chapterId;

  Topic({
    required this.id,
    required this.name,
    required this.chapterId,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      chapterId: json['chapterId'] as int? ?? 0,
    );
  }
}

class Question {
  final int id;
  final String questionText;
  final List<String> options;
  final String correctAnswer;
  final int topicId;

  Question({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctAnswer,
    required this.topicId,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as int? ?? 0,
      questionText: json['questionText'] as String? ?? '',
      options: (json['options'] as List?)?.cast<String>() ?? [],
      correctAnswer: json['correctAnswer'] as String? ?? '',
      topicId: json['topicId'] as int? ?? 0,
    );
  }
}

// State
class QuizState {
  final List<Chapter> chapters;
  final List<Topic> topics;
  final List<Question> questions;
  final Map<String, dynamic> questionCounts;
  final bool isLoadingChapters;
  final bool isLoadingTopics;
  final bool isLoadingQuestions;
  final bool isLoadingCounts;
  final String? error;

  QuizState({
    this.chapters = const [],
    this.topics = const [],
    this.questions = const [],
    this.questionCounts = const {},
    this.isLoadingChapters = false,
    this.isLoadingTopics = false,
    this.isLoadingQuestions = false,
    this.isLoadingCounts = false,
    this.error,
  });

  QuizState copyWith({
    List<Chapter>? chapters,
    List<Topic>? topics,
    List<Question>? questions,
    Map<String, dynamic>? questionCounts,
    bool? isLoadingChapters,
    bool? isLoadingTopics,
    bool? isLoadingQuestions,
    bool? isLoadingCounts,
    String? error,
  }) {
    return QuizState(
      chapters: chapters ?? this.chapters,
      topics: topics ?? this.topics,
      questions: questions ?? this.questions,
      questionCounts: questionCounts ?? this.questionCounts,
      isLoadingChapters: isLoadingChapters ?? this.isLoadingChapters,
      isLoadingTopics: isLoadingTopics ?? this.isLoadingTopics,
      isLoadingQuestions: isLoadingQuestions ?? this.isLoadingQuestions,
      isLoadingCounts: isLoadingCounts ?? this.isLoadingCounts,
      error: error,
    );
  }
}

// Controller
class QuizController extends StateNotifier<QuizState> {
  QuizController(this._repository) : super(QuizState());

  final QuizRepository _repository;

  Future<void> fetchChapters(int subjectId) async {
    state = state.copyWith(isLoadingChapters: true, error: null);

    try {
      final chaptersRaw = await _repository.fetchChaptersBySubject(subjectId: subjectId);
      final chapters = chaptersRaw.map((c) => Chapter.fromJson(c)).toList();

      state = state.copyWith(
        chapters: chapters,
        isLoadingChapters: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingChapters: false,
        error: 'Failed to load chapters: ${e.toString()}',
      );
    }
  }

  Future<void> fetchTopics(List<int> chapterIds) async {
    state = state.copyWith(isLoadingTopics: true, error: null);

    try {
      final topicsRaw = await _repository.fetchTopicsByChapters(chapterIds: chapterIds);
      final topics = topicsRaw.map((t) => Topic.fromJson(t)).toList();

      state = state.copyWith(
        topics: topics,
        isLoadingTopics: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingTopics: false,
        error: 'Failed to load topics: ${e.toString()}',
      );
    }
  }

  Future<void> fetchQuestions(List<int> topicIds) async {
    state = state.copyWith(isLoadingQuestions: true, error: null);

    try {
      final questionsRaw = await _repository.fetchMCQsByTopics(topicIds: topicIds);
      final questions = questionsRaw.map((q) => Question.fromJson(q)).toList();

      state = state.copyWith(
        questions: questions,
        isLoadingQuestions: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingQuestions: false,
        error: 'Failed to load questions: ${e.toString()}',
      );
    }
  }

  Future<void> fetchQuestionCounts(List<int> topicIds) async {
    state = state.copyWith(isLoadingCounts: true, error: null);

    try {
      final counts = await _repository.fetchQuestionCounts(topicIds: topicIds);

      state = state.copyWith(
        questionCounts: counts,
        isLoadingCounts: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingCounts: false,
        error: 'Failed to load question counts: ${e.toString()}',
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final quizLocalDataSourceProvider = Provider<QuizLocalDataSource>((ref) {
  return QuizLocalDataSource();
});

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  final dio = ref.read(dioProvider);
  final chaptersRemote = ChaptersRemoteDataSource(dio);
  final topicsRemote = TopicsRemoteDataSource(dio);
  final questionsRemote = QuestionsRemoteDataSource(dio);
  final local = ref.read(quizLocalDataSourceProvider);
  final isOnline = ref.watch(isOnlineProvider);

  return QuizRepository(
    chaptersRemoteDataSource: chaptersRemote,
    topicsRemoteDataSource: topicsRemote,
    questionsRemoteDataSource: questionsRemote,
    localDataSource: local,
    isOnline: isOnline,
  );
});

final quizControllerProvider = StateNotifierProvider<QuizController, QuizState>((ref) {
  final repository = ref.read(quizRepositoryProvider);
  return QuizController(repository);
});
