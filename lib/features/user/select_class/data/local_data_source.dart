import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:ticklearn_app/services/local_db_service.dart';

class SelectClassLocalDataSource {
  SelectClassLocalDataSource({
    required this.cacheBox,
    required this.settingsBox,
  });

  final Box cacheBox;
  final Box settingsBox;

  static const String _classesCacheKey = 'classes_cache';
  static const String _selectedClassIdKey = LocalDbService.selectedClassIdKey;

  List<Map<String, dynamic>>? readCachedClasses() {
    final raw = cacheBox.get(_classesCacheKey);

    if (raw is! List) return null;
    debugPrint("Read Cached Classes = ${raw.toString()}");
    return raw
        .whereType<Map>() // each item should be a Map
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  Future<void> saveCachedClasses(List<Map<String, dynamic>> list) async {
    await cacheBox.put(_classesCacheKey, list);
  }

  int? getSelectedClassId() {
    final v = settingsBox.get(_selectedClassIdKey);
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }

  Future<void> setSelectedClassId(int id) async {
    await settingsBox.put(_selectedClassIdKey, id);
  }
}
