import 'package:ticklearn_app/features/user/topic_select/data/topic_select_local_data_source.dart';
import 'package:ticklearn_app/features/user/topic_select/data/topic_select_remote_data_source.dart';

class TopicSelectRepository {
  TopicSelectRepository({
    required TopicSelectRemoteDataSource remoteDataSource,
    required TopicSelectLocalDataSource localDataSource,
    required bool isOnline,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _isOnline = isOnline;

  final TopicSelectRemoteDataSource _remoteDataSource;
  final TopicSelectLocalDataSource _localDataSource;
  final bool _isOnline;

  // Fetch topics with cache-first strategy (SWR)
  Future<List<Map<String, dynamic>>> fetchTopicsByChapters({
    required List<int> chapterIds,
  }) async {
    // Try cache first
    final cached = _localDataSource.getCachedTopics(chapterIds);
    if (cached != null && cached.isNotEmpty) {
      // Return cached immediately (Stale-While-Revalidate)
      if (_isOnline) {
        // Fetch fresh in background and update cache
        _remoteDataSource.fetchTopicsByChapters(chapterIds: chapterIds).then((fresh) {
          _localDataSource.cacheTopics(chapterIds, fresh);
        }).catchError((_) {
          // Ignore background fetch errors
        });
      }
      return cached;
    }

    // No cache, fetch from API if online
    if (_isOnline) {
      final topics = await _remoteDataSource.fetchTopicsByChapters(chapterIds: chapterIds);
      await _localDataSource.cacheTopics(chapterIds, topics);
      return topics;
    }

    // Offline and no cache
    throw Exception('No cached topics available and device is offline.');
  }

  // Fetch question counts with cache-first strategy
  Future<Map<String, dynamic>> fetchQuestionCounts({
    required List<int> topicIds,
  }) async {
    // Try cache first
    final cached = _localDataSource.getCachedQuestionCounts(topicIds);
    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _remoteDataSource.fetchQuestionCounts(topicIds: topicIds).then((fresh) {
          _localDataSource.cacheQuestionCounts(topicIds, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    // No cache, fetch from API if online
    if (_isOnline) {
      final counts = await _remoteDataSource.fetchQuestionCounts(topicIds: topicIds);
      await _localDataSource.cacheQuestionCounts(topicIds, counts);
      return counts;
    }

    // Offline and no cache
    throw Exception('No cached question counts available and device is offline.');
  }
}
