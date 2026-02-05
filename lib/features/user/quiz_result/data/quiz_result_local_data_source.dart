import 'package:hive/hive.dart';

class QuizResultLocalDataSource {
  static const String _boxName = 'cacheBox';
  static const String _resultsKey = 'quiz_results_';

  Box get _box => Hive.box(_boxName);

  // Save quiz result
  Future<void> saveQuizResult(String quizId, Map<String, dynamic> result) async {
    final key = _resultsKey + quizId;
    await _box.put(key, result);
  }

  // Get saved quiz result
  Map<String, dynamic>? getQuizResult(String quizId) {
    final key = _resultsKey + quizId;
    final data = _box.get(key);
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  // Get all quiz results
  List<Map<String, dynamic>> getAllQuizResults() {
    final results = <Map<String, dynamic>>[];
    for (var key in _box.keys) {
      if (key.toString().startsWith(_resultsKey)) {
        final data = _box.get(key);
        if (data is Map) {
          results.add(Map<String, dynamic>.from(data));
        }
      }
    }
    return results;
  }

  // Clear all quiz results cache
  Future<void> clearCache() async {
    final keysToDelete = _box.keys
        .where((key) => key.toString().startsWith(_resultsKey))
        .toList();
    await _box.deleteAll(keysToDelete);
  }
}
