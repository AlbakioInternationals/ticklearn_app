import 'package:ticklearn_app/features/user/quiz/data/questions_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quick_test/data/quick_test_local_data_source.dart';

class QuickTestRepository {
  QuickTestRepository({
    required QuestionsRemoteDataSource remoteDataSource,
    required QuickTestLocalDataSource localDataSource,
    required bool isOnline,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _isOnline = isOnline;

  final QuestionsRemoteDataSource _remoteDataSource;
  final QuickTestLocalDataSource _localDataSource;
  final bool _isOnline;

  // Fetch questions with cache-first strategy (SWR)
  Future<List<Map<String, dynamic>>> fetchQuestions({
    required List<int> topicIds,
  }) async {
    final cached = _localDataSource.getCachedQuestions(topicIds);
    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _remoteDataSource.fetchMCQsByTopics(topicIds: topicIds).then((fresh) {
          _localDataSource.cacheQuestions(topicIds, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final questions = await _remoteDataSource.fetchMCQsByTopics(topicIds: topicIds);
      await _localDataSource.cacheQuestions(topicIds, questions);
      return questions;
    }

    throw Exception('No cached questions available and device is offline.');
  }
}
