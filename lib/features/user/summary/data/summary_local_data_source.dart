import 'package:hive/hive.dart';

class SummaryLocalDataSource {
  static const String _boxName = 'cacheBox';
  static const String _summaryKey = 'user_summary';

  Box get _box => Hive.box(_boxName);

  Future<void> cacheSummary(Map<String, dynamic> summary) async {
    await _box.put(_summaryKey, summary);
  }

  Map<String, dynamic>? getCachedSummary() {
    final data = _box.get(_summaryKey);
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  Future<void> clearCache() async {
    await _box.delete(_summaryKey);
  }
}
