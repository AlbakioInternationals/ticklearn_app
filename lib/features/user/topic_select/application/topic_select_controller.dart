import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/features/user/topic_select/data/topic_select_local_data_source.dart';
import 'package:ticklearn_app/features/user/topic_select/data/topic_select_remote_data_source.dart';
import 'package:ticklearn_app/features/user/topic_select/data/topic_select_repository.dart';

// Models
class Topic {
  final int id;
  final String name;
  final int chapterId;
  final String chapterName;

  Topic({
    required this.id,
    required this.name,
    required this.chapterId,
    required this.chapterName,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      chapterId: json['chapterId'] as int? ?? 0,
      chapterName: json['chapterName'] as String? ?? '',
    );
  }
}

class QuestionCounts {
  final int mcqs;
  final int shortQs;

  QuestionCounts({required this.mcqs, required this.shortQs});

  factory QuestionCounts.fromJson(Map<String, dynamic> json) {
    return QuestionCounts(
      mcqs: json['mcqs'] as int? ?? 0,
      shortQs: json['shortQs'] as int? ?? 0,
    );
  }
}

// State
class TopicSelectState {
  final Map<String, List<Topic>> groupedTopics;
  final Set<int> selectedTopicIds;
  final bool isLoadingTopics;
  final bool isLoadingCounts;
  final String? error;
  final QuestionCounts? questionCounts;

  TopicSelectState({
    this.groupedTopics = const {},
    this.selectedTopicIds = const {},
    this.isLoadingTopics = false,
    this.isLoadingCounts = false,
    this.error,
    this.questionCounts,
  });

  TopicSelectState copyWith({
    Map<String, List<Topic>>? groupedTopics,
    Set<int>? selectedTopicIds,
    bool? isLoadingTopics,
    bool? isLoadingCounts,
    String? error,
    QuestionCounts? questionCounts,
  }) {
    return TopicSelectState(
      groupedTopics: groupedTopics ?? this.groupedTopics,
      selectedTopicIds: selectedTopicIds ?? this.selectedTopicIds,
      isLoadingTopics: isLoadingTopics ?? this.isLoadingTopics,
      isLoadingCounts: isLoadingCounts ?? this.isLoadingCounts,
      error: error,
      questionCounts: questionCounts ?? this.questionCounts,
    );
  }
}

// Controller
class TopicSelectController extends StateNotifier<TopicSelectState> {
  TopicSelectController(this._repository) : super(TopicSelectState());

  final TopicSelectRepository _repository;

  Future<void> fetchTopics(List<int> chapterIds) async {
    state = state.copyWith(isLoadingTopics: true, error: null);

    try {
      final topicsRaw = await _repository.fetchTopicsByChapters(chapterIds: chapterIds);
      final allTopics = topicsRaw.map((t) => Topic.fromJson(t)).toList();

      final Map<String, List<Topic>> grouped = {};
      for (var topic in allTopics) {
        if (!grouped.containsKey(topic.chapterName)) {
          grouped[topic.chapterName] = [];
        }
        grouped[topic.chapterName]!.add(topic);
      }

      state = state.copyWith(
        groupedTopics: grouped,
        isLoadingTopics: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingTopics: false,
        error: 'Failed to load topics: ${e.toString()}',
      );
    }
  }

  void toggleTopic(int id) {
    final updated = Set<int>.from(state.selectedTopicIds);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    state = state.copyWith(selectedTopicIds: updated);
  }

  Future<void> fetchQuestionCounts() async {
    if (state.selectedTopicIds.isEmpty) return;

    state = state.copyWith(isLoadingCounts: true);

    try {
      final countsRaw = await _repository.fetchQuestionCounts(
        topicIds: state.selectedTopicIds.toList(),
      );
      final counts = QuestionCounts.fromJson(countsRaw);

      state = state.copyWith(
        questionCounts: counts,
        isLoadingCounts: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingCounts: false,
        error: 'Failed to load question counts: $e',
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final topicSelectRemoteDataSourceProvider = Provider<TopicSelectRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return TopicSelectRemoteDataSource(dio);
});

final topicSelectLocalDataSourceProvider = Provider<TopicSelectLocalDataSource>((ref) {
  return TopicSelectLocalDataSource();
});

final topicSelectRepositoryProvider = Provider<TopicSelectRepository>((ref) {
  final remote = ref.read(topicSelectRemoteDataSourceProvider);
  final local = ref.read(topicSelectLocalDataSourceProvider);
  final isOnline = ref.watch(isOnlineProvider);
  return TopicSelectRepository(
    remoteDataSource: remote,
    localDataSource: local,
    isOnline: isOnline,
  );
});

final topicSelectControllerProvider =
    StateNotifierProvider<TopicSelectController, TopicSelectState>((ref) {
  final repository = ref.read(topicSelectRepositoryProvider);
  return TopicSelectController(repository);
});
