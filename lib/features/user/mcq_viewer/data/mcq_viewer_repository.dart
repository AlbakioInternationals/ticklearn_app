import 'package:ticklearn_app/features/user/quiz/data/questions_remote_data_source.dart';
import 'package:ticklearn_app/features/user/mcq_viewer/data/mcq_viewer_local_data_source.dart';

class MCQViewerRepository {
  MCQViewerRepository({
    required QuestionsRemoteDataSource remoteDataSource,
    required MCQViewerLocalDataSource localDataSource,
    required bool isOnline,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _isOnline = isOnline;

  final QuestionsRemoteDataSource _remoteDataSource;
  final MCQViewerLocalDataSource _localDataSource;
  final bool _isOnline;

  // Fetch questions by topics with cache-first strategy
  Future<List<Map<String, dynamic>>> fetchQuestionsByTopics({
    required List<int> topicIds,
  }) async {
    final quizId = topicIds.join('_');
    final cached = _localDataSource.getCachedQuestions(quizId);

    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _remoteDataSource.fetchMCQsByTopics(topicIds: topicIds).then((fresh) {
          _localDataSource.cacheQuestions(quizId, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final questions = await _remoteDataSource.fetchMCQsByTopics(topicIds: topicIds);
      await _localDataSource.cacheQuestions(quizId, questions);
      return questions;
    }

    throw Exception('No cached questions available and device is offline.');
  }

  // Fetch questions by chapter with cache-first strategy
  Future<List<Map<String, dynamic>>> fetchQuestionsByChapter({
    required int chapterId,
  }) async {
    final quizId = 'chapter_$chapterId';
    final cached = _localDataSource.getCachedQuestions(quizId);

    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _remoteDataSource.fetchMCQsByChapter(chapterId: chapterId).then((fresh) {
          _localDataSource.cacheQuestions(quizId, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final questions = await _remoteDataSource.fetchMCQsByChapter(chapterId: chapterId);
      await _localDataSource.cacheQuestions(quizId, questions);
      return questions;
    }

    throw Exception('No cached questions available and device is offline.');
  }
}
