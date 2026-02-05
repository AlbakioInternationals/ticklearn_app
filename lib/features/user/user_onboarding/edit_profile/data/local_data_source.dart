import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';

class EditProfileLocalDataSource {
  EditProfileLocalDataSource({
    required this.settingsBox,
    required this.cacheBox,
  });

  final Box settingsBox; // small flags
  final Box cacheBox; // larger cached JSON data

  // constant key name for Hive settings key Box
  static const String kProfileComplete = 'profile_complete';

  // creates a unique cache key for each user
  static String profileCacheKey(String email) => 'cached_profile_$email';

  // Always return true or false, never returns null
  bool getProfileComplete() {
    return (settingsBox.get(kProfileComplete)
            as bool? // bool if it exists, otherwise allow null
            ) ??
        false;
  }

  Future<void> setProfileComplete(bool value) async {
    await settingsBox.put(kProfileComplete, value);
  }

  Map<String, dynamic>? readCachedProfile(String email) {
    final raw = cacheBox.get(profileCacheKey(email));
    if (raw is Map) {
      debugPrint(
        "Cache Box data using profileCacheKey:\n ${Map<String, dynamic>.from(raw)}",
      );
      return Map<String, dynamic>.from(raw);
    }

    return null;
  }

  Future<void> saveCachedProfile(
    String email,
    Map<String, dynamic> json,
  ) async {
    await cacheBox.put(profileCacheKey(email), json);
  }
}