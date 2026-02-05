import 'package:ticklearn_app/features/user/quiz/data/chapters_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/topics_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/questions_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/quiz_local_data_source.dart';

class QuizRepository {
  QuizRepository({
    required ChaptersRemoteDataSource chaptersRemoteDataSource,
    required TopicsRemoteDataSource topicsRemoteDataSource,
    required QuestionsRemoteDataSource questionsRemoteDataSource,
    required QuizLocalDataSource localDataSource,
    required bool isOnline,
  })  : _chaptersRemoteDataSource = chaptersRemoteDataSource,
        _topicsRemoteDataSource = topicsRemoteDataSource,
        _questionsRemoteDataSource = questionsRemoteDataSource,
        _localDataSource = localDataSource,
        _isOnline = isOnline;

  final ChaptersRemoteDataSource _chaptersRemoteDataSource;
  final TopicsRemoteDataSource _topicsRemoteDataSource;
  final QuestionsRemoteDataSource _questionsRemoteDataSource;
  final QuizLocalDataSource _localDataSource;
  final bool _isOnline;

  // Fetch chapters with cache-first strategy (SWR)
  Future<List<Map<String, dynamic>>> fetchChaptersBySubject({
    required int subjectId,
  }) async {
    final cached = _localDataSource.getCachedChapters(subjectId);
    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _chaptersRemoteDataSource.fetchChaptersBySubject(subjectId: subjectId).then((fresh) {
          _localDataSource.cacheChapters(subjectId, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final chapters = await _chaptersRemoteDataSource.fetchChaptersBySubject(subjectId: subjectId);
      await _localDataSource.cacheChapters(subjectId, chapters);
      return chapters;
    }

    throw Exception('No cached chapters available and device is offline.');
  }

  // Fetch topics with cache-first strategy
  Future<List<Map<String, dynamic>>> fetchTopicsByChapters({
    required List<int> chapterIds,
  }) async {
    final cached = _localDataSource.getCachedTopics(chapterIds);
    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _topicsRemoteDataSource.fetchTopicsByChapters(chapterIds: chapterIds).then((fresh) {
          _localDataSource.cacheTopics(chapterIds, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final topics = await _topicsRemoteDataSource.fetchTopicsByChapters(chapterIds: chapterIds);
      await _localDataSource.cacheTopics(chapterIds, topics);
      return topics;
    }

    throw Exception('No cached topics available and device is offline.');
  }

  // Fetch questions with cache-first strategy
  Future<List<Map<String, dynamic>>> fetchMCQsByTopics({
    required List<int> topicIds,
  }) async {
    final cached = _localDataSource.getCachedQuestions(topicIds);
    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _questionsRemoteDataSource.fetchMCQsByTopics(topicIds: topicIds).then((fresh) {
          _localDataSource.cacheQuestions(topicIds, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final questions = await _questionsRemoteDataSource.fetchMCQsByTopics(topicIds: topicIds);
      await _localDataSource.cacheQuestions(topicIds, questions);
      return questions;
    }

    throw Exception('No cached questions available and device is offline.');
  }

  // Fetch question counts
  Future<Map<String, dynamic>> fetchQuestionCounts({
    required List<int> topicIds,
  }) async {
    final cached = _localDataSource.getCachedQuestionCounts(topicIds);
    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _questionsRemoteDataSource.fetchQuestionCounts(topicIds: topicIds).then((fresh) {
          _localDataSource.cacheQuestionCounts(topicIds, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final counts = await _questionsRemoteDataSource.fetchQuestionCounts(topicIds: topicIds);
      await _localDataSource.cacheQuestionCounts(topicIds, counts);
      return counts;
    }

    throw Exception('No cached question counts available and device is offline.');
  }
}
