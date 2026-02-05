import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/models/classes.dart';
import 'package:ticklearn_app/services/local_db_service.dart';

import 'package:ticklearn_app/features/user/select_class/data/local_data_source.dart';
import 'package:ticklearn_app/features/user/select_class/data/remote_data_source.dart';
import 'package:ticklearn_app/features/user/select_class/data/repository.dart';

// ---------------------------------------------------------------------------
// STATE
class SelectClassState {
  final bool loading;
  final String? error;
  final List<Classes> classes;

  const SelectClassState({
    this.loading = false,
    this.error,
    this.classes = const [],
  });

  SelectClassState copyWith({
    bool? loading,
    String? error,
    bool clearError = false,
    List<Classes>? classes,
  }) {
    return SelectClassState(
      loading: loading ?? this.loading,
      // error: error,
      error: clearError ? null : (error ?? this.error),
      classes: classes ?? this.classes,
    );
  }
}

// ---------------------------------------------------------------------------
// REPOSITORY PROVIDER
final selectClassRepositoryProvider = Provider<SelectClassRepository>((ref) {
  final dio = ref.read(dioProvider);

  final Box settings = LocalDbService.settings;
  final Box cache = LocalDbService.cache;

  final local = SelectClassLocalDataSource(
    cacheBox: cache,
    settingsBox: settings,
  );

  final remote = SelectClassRemoteDataSource(dio);

  return SelectClassRepository(remote, local);
});

// ---------------------------------------------------------------------------
// CONTROLLER PROVIDER
final selectClassControllerProvider =
    StateNotifierProvider<SelectClassController, SelectClassState>((ref) {
      final repo = ref.read(selectClassRepositoryProvider);
      return SelectClassController(repo);
    });

// ---------------------------------------------------------------------------
// CONTROLLER
class SelectClassController extends StateNotifier<SelectClassState> {
  SelectClassController(this._repo) : super(const SelectClassState());

  final SelectClassRepository _repo;

  Future<void> load() async {
    // CACHE FIRST
    final cached = _repo.readCache();
    if (cached != null && cached.isNotEmpty) {
      final list = cached
          .map((e) => Classes.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      state = state.copyWith(classes: list);
    }

    state = state.copyWith(loading: true, clearError: true);

    try {
      final fresh = await _repo.fetchAndCache();
      final list = fresh
          .map((e) => Classes.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      state = state.copyWith(classes: list, loading: false, clearError: true);
    } on AppException catch (e) {
      state = state.copyWith(error: e.message, loading: false);
    } catch (_) {
      state = state.copyWith(
        error: 'Something went wrong. Please try again.',
        loading: false,
      );
    }
  }

  Future<void> rememberSelectedClass(int classId) async {
    await _repo.saveLastSelectedClassId(classId);
  }
}
