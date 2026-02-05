import 'package:hive/hive.dart';

class QuickTestLocalDataSource {
  static const String _boxName = 'cacheBox';
  static const String _questionsKey = 'quick_test_questions_';

  Box get _box => Hive.box(_boxName);

  // Cache questions for quick test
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

  // Clear all quick test cache
  Future<void> clearCache() async {
    final keysToDelete = _box.keys
        .where((key) => key.toString().startsWith(_questionsKey))
        .toList();
    await _box.deleteAll(keysToDelete);
  }
}
