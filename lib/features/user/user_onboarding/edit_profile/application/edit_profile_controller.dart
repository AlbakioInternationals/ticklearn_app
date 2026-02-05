import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/services/local_db_service.dart';
import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/data/local_data_source.dart';
import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/data/remote_data_source.dart';
import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/data/repository.dart';

// ---------------------------------------------------------------------------
// Error State Handler
final editProfileErrorProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);
// loading State Handler
final editProfileLoadingProvider = StateProvider.autoDispose<bool>(
  (ref) => false,
);
// Holds selected gender in a clean way
final selectedGenderProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);
// Hold the user name
final fullNameProvider = StateProvider.autoDispose<String>((ref) => "");
// Holds the locally selected profile image
final selectedProfileImageProvider = StateProvider.autoDispose<File?>(
  (ref) => null,
);

// ---------------------------------------------------------------------------
final editProfileControllerProvider =
    StateNotifierProvider<EditProfileController, EditProfileState>((ref) {
      final repo = ref.read(editProfileRepositoryProvider);
      return EditProfileController(ref, repo);
    });

// ---------------------------------------------------------------------------
// Providers (same file, no extra files) {Init the Repository}
final editProfileRepositoryProvider = Provider<EditProfileRepository>((ref) {
  final dio = ref.read(dioProvider);

  final Box settings = LocalDbService.settings;
  final Box cache = LocalDbService.cache;
  // init the constructor for Local DB
  final local = EditProfileLocalDataSource(
    settingsBox: settings,
    cacheBox: cache,
  );

  // init the constructor fetching Data
  final remote = EditProfileRemoteDataSource(dio);

  return EditProfileRepository(remote, local);
});

// ---------------------------------------------------------------------------
// State
class EditProfileState {
  final bool loading;
  final String? error;
  final Map<String, dynamic>? profile;

  const EditProfileState({this.loading = false, this.error, this.profile});

  EditProfileState copyWith({
    bool? loading,
    String? error,
    Map<String, dynamic>? profile,
  }) {
    return EditProfileState(
      loading: loading ?? this.loading,
      error: error,
      profile: profile ?? this.profile,
    );
  }
}

// ---------------------------------------------------------------------------
// Profile Controller
class EditProfileController extends StateNotifier<EditProfileState> {
  EditProfileController(this._ref, this._repo)
    : super(const EditProfileState());

  final Ref _ref;
  final EditProfileRepository _repo;

  Future<void> load() async {
    final auth = _ref.read(authProvider);
    final email = auth.user?.email; // based on your AuthUser model
    if (email == null) {
      state = state.copyWith(error: 'No session found. Please login.');
      return;
    }

    // 1) show cache first
    final cached = _repo.readCache(email);
    if (cached != null) {
      state = state.copyWith(profile: cached);
    }

    // 2) fetch fresh (if possible)
    state = state.copyWith(loading: true, error: null);
    try {
      final fresh = await _repo.fetchAndCache(email);
      state = state.copyWith(loading: false, profile: fresh);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<bool> save({
    required bool isOnline,
    required String fullName,
    required String gender,
    required String birthday, // YYYY-MM-DD
    required String phoneNumber,
    required String schoolName,
    File? profilePicture,
  }) async {
    if (!isOnline) {
      state = state.copyWith(error: 'Internet required to save profile.');
      return false;
    }

    final auth = _ref.read(authProvider);
    final email = auth.user?.email;
    if (email == null) {
      state = state.copyWith(error: 'Session expired. Please login again.');
      return false;
    }

    state = state.copyWith(loading: true, error: null);
    try {
      await _repo.submit(
        email: email,
        fullName: fullName,
        gender: gender,
        birthday: birthday,
        phoneNumber: phoneNumber,
        schoolName: schoolName,
        profilePicture: profilePicture,
      );
      state = state.copyWith(loading: false);
      return true;
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
      return false;
    }
  }

  Future<void> skip() => _repo.skip();
}
