import 'package:hive/hive.dart';

class ChaptersLocalDataSource {
  static const String _boxName = 'cacheBox';
  static const String _chaptersKey = 'chapters_subject_';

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

  // Clear all chapters cache
  Future<void> clearCache() async {
    final keysToDelete = _box.keys
        .where((key) => key.toString().startsWith(_chaptersKey))
        .toList();
    await _box.deleteAll(keysToDelete);
  }
}
