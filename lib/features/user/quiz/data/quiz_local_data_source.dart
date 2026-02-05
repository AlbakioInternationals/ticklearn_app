import 'package:hive/hive.dart';

class QuizLocalDataSource {
  static const String _boxName = 'cacheBox';
  static const String _chaptersKey = 'chapters_subject_';
  static const String _topicsKey = 'topics_chapters_';
  static const String _questionsKey = 'questions_topics_';
  static const String _countsKey = 'question_counts_';

  Box get _box => Hive.box(_boxName);

  // Cache chapters by subject ID
  Future<void> cacheChapters(int subjectId, List<Map<String, dynamic>> chapters) async {
    final key = _chaptersKey + subjectId.toString();
    await _box.put(key, chapters);
  }

  List<Map<String, dynamic>>? getCachedChapters(int subjectId) {
    final key = _chaptersKey + subjectId.toString();
    final data = _box.get(key);
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return null;
  }

  // Cache topics by chapter IDs
  Future<void> cacheTopics(List<int> chapterIds, List<Map<String, dynamic>> topics) async {
    final key = _topicsKey + chapterIds.join('_');
    await _box.put(key, topics);
  }

  List<Map<String, dynamic>>? getCachedTopics(List<int> chapterIds) {
    final key = _topicsKey + chapterIds.join('_');
    final data = _box.get(key);
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return null;
  }

  // Cache questions by topic IDs
  Future<void> cacheQuestions(List<int> topicIds, List<Map<String, dynamic>> questions) async {
    final key = _questionsKey + topicIds.join('_');
    await _box.put(key, questions);
  }

  List<Map<String, dynamic>>? getCachedQuestions(List<int> topicIds) {
    final key = _questionsKey + topicIds.join('_');
    final data = _box.get(key);
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return null;
  }

  // Cache question counts by topic IDs
  Future<void> cacheQuestionCounts(List<int> topicIds, Map<String, dynamic> counts) async {
    final key = _countsKey + topicIds.join('_');
    await _box.put(key, counts);
  }

  Map<String, dynamic>? getCachedQuestionCounts(List<int> topicIds) {
    final key = _countsKey + topicIds.join('_');
    final data = _box.get(key);
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  // Clear all quiz cache
  Future<void> clearCache() async {
    final keysToDelete = _box.keys
        .where((key) =>
            key.toString().startsWith(_chaptersKey) ||
            key.toString().startsWith(_topicsKey) ||
            key.toString().startsWith(_questionsKey) ||
            key.toString().startsWith(_countsKey))
        .toList();
    await _box.deleteAll(keysToDelete);
  }
}
