import 'package:hive/hive.dart';

class HomeLocalDataSource {
  HomeLocalDataSource({required this.cacheBox});

  final Box cacheBox;

  String _key(int classId) => 'subjects_by_class_$classId';

  List<dynamic>? readSubjectsRaw(int classId) {
    final data = cacheBox.get(_key(classId));
    if (data is List) return data;
    return null;
  }

  Future<void> writeSubjectsRaw(
    int classId,
    List<Map<String, dynamic>> raw,
  ) async => await cacheBox.put(_key(classId), raw);

  Future<void> clearSubjects(int classId) async =>
      await cacheBox.delete(_key(classId));
}
