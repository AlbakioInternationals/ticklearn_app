import 'package:hive/hive.dart';

class MCQViewerLocalDataSource {
  static const String _boxName = 'cacheBox';
  static const String _questionsKey = 'mcq_viewer_questions_';

  Box get _box => Hive.box(_boxName);

  // Cache questions for MCQ viewer
  Future<void> cacheQuestions(String quizId, List<Map<String, dynamic>> questions) async {
    final key = _questionsKey + quizId;
    await _box.put(key, questions);
  }

  List<Map<String, dynamic>>? getCachedQuestions(String quizId) {
    final key = _questionsKey + quizId;
    final data = _box.get(key);
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return null;
  }

  // Clear all MCQ viewer cache
  Future<void> clearCache() async {
    final keysToDelete = _box.keys
        .where((key) => key.toString().startsWith(_questionsKey))
        .toList();
    await _box.deleteAll(keysToDelete);
  }
}
