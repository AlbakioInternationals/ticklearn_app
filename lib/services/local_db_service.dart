import 'package:hive_flutter/hive_flutter.dart';

class LocalDbService {
  static const settingsBox = 'settingsBox';
  static const cacheBox = 'cacheBox';

  static const String selectedClassIdKey = 'selected_class_id';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(settingsBox);
    await Hive.openBox(cacheBox);
  }

  static Box get settings => Hive.box(settingsBox);
  static Box get cache => Hive.box(cacheBox);

  static int? getSelectedClassId() {
    final v = settings.get(selectedClassIdKey);
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }

  static Future<void> clearUserData() async {
    await settings.delete(selectedClassIdKey);
    await cache.clear();
  }
}
