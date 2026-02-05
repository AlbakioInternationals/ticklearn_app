import 'dart:io';

import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/data/local_data_source.dart';
import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/data/remote_data_source.dart';

class EditProfileRepository {
  EditProfileRepository(this._remote, this._local);

  final EditProfileRemoteDataSource _remote;
  final EditProfileLocalDataSource _local;

  Map<String, dynamic>? readCache(String email) =>
      _local.readCachedProfile(email);

  bool isProfileCompleteCached() => _local.getProfileComplete();

  Future<Map<String, dynamic>> fetchAndCache(String email) async {
    final fresh = await _remote.getProfile(email);
    await _local.saveCachedProfile(email, fresh);
    return fresh;
  }

  Future<void> submit({
    required String email,
    required String fullName,
    required String gender,
    required String birthday,
    required String phoneNumber,
    required String schoolName,
    File? profilePicture,
  }) async {
    await _remote.editProfile(
      email: email,
      fullName: fullName,
      gender: gender,
      birthday: birthday,
      phoneNumber: phoneNumber,
      schoolName: schoolName,
      profilePicture: profilePicture,
    );

    // Refresh cache and mark complete
    final fresh = await _remote.getProfile(email);
    await _local.saveCachedProfile(email, fresh);
    await _local.setProfileComplete(true);
  }

  Future<void> skip() async {
    // Don't mark complete true
    await _local.setProfileComplete(false);
  }
}
