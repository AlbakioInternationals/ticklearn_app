import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/features/user/subjects/data/subjects_local_data_source.dart';
import 'package:ticklearn_app/features/user/subjects/data/subjects_remote_data_source.dart';
import 'package:ticklearn_app/features/user/subjects/data/subjects_repository.dart';

// Models
class Subject {
  final int id;
  final String name;
  final String? description;
  final String? logoUrl;
  final bool isLocked;

  Subject({
    required this.id,
    required this.name,
    this.description,
    this.logoUrl,
    this.isLocked = false,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      logoUrl: json['logoUrl'] as String?,
      isLocked: json['isLocked'] as bool? ?? false,
    );
  }
}

// State
class SubjectsState {
  final List<Subject> subjects;
  final bool isLoading;
  final String? error;

  SubjectsState({
    this.subjects = const [],
    this.isLoading = false,
    this.error,
  });

  SubjectsState copyWith({
    List<Subject>? subjects,
    bool? isLoading,
    String? error,
  }) {
    return SubjectsState(
      subjects: subjects ?? this.subjects,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Controller
class SubjectsController extends StateNotifier<SubjectsState> {
  SubjectsController(this._repository) : super(SubjectsState());

  final SubjectsRepository _repository;

  Future<void> fetchSubjects(int classId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final subjectsRaw = await _repository.fetchSubjectsByClass(classId: classId);
      final subjects = subjectsRaw.map((s) => Subject.fromJson(s)).toList();

      state = state.copyWith(
        subjects: subjects,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load subjects: ${e.toString()}',
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final subjectsRemoteDataSourceProvider = Provider<SubjectsRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return SubjectsRemoteDataSource(dio);
});

final subjectsLocalDataSourceProvider = Provider<SubjectsLocalDataSource>((ref) {
  return SubjectsLocalDataSource();
});

final subjectsRepositoryProvider = Provider<SubjectsRepository>((ref) {
  final remote = ref.read(subjectsRemoteDataSourceProvider);
  final local = ref.read(subjectsLocalDataSourceProvider);
  final isOnline = ref.watch(isOnlineProvider);
  return SubjectsRepository(
    remoteDataSource: remote,
    localDataSource: local,
    isOnline: isOnline,
  );
});

final subjectsControllerProvider =
    StateNotifierProvider<SubjectsController, SubjectsState>((ref) {
  final repository = ref.read(subjectsRepositoryProvider);
  return SubjectsController(repository);
});
