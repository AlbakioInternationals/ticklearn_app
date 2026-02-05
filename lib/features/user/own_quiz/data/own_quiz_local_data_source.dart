import 'package:hive/hive.dart';

class OwnQuizLocalDataSource {
  static const String _boxName = 'cacheBox';
  static const String _subjectsKey = 'own_quiz_subjects_';
  static const String _chaptersKey = 'own_quiz_chapters_';

  Box get _box => Hive.box(_boxName);

  // Cache subjects for own quiz
  Future<void> cacheSubjects(int classId, List<Map<String, dynamic>> subjects) async {
    final key = _subjectsKey + classId.toString();
    await _box.put(key, subjects);
  }

  List<Map<String, dynamic>>? getCachedSubjects(int classId) {
    final key = _subjectsKey + classId.toString();
    final data = _box.get(key);
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return null;
  }

  // Cache chapters for own quiz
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

  // Clear all own quiz cache
  Future<void> clearCache() async {
    final keysToDelete = _box.keys
        .where((key) =>
            key.toString().startsWith(_subjectsKey) ||
            key.toString().startsWith(_chaptersKey))
        .toList();
    await _box.deleteAll(keysToDelete);
  }
}
