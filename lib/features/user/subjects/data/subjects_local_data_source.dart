import 'package:hive/hive.dart';

class SubjectsLocalDataSource {
  static const String _boxName = 'cacheBox';
  static const String _subjectsKey = 'subjects_class_';

  Box get _box => Hive.box(_boxName);

  // Cache subjects by class ID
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

  // Clear all subjects cache
  Future<void> clearCache() async {
    final keysToDelete = _box.keys
        .where((key) => key.toString().startsWith(_subjectsKey))
        .toList();
    await _box.deleteAll(keysToDelete);
  }
}
