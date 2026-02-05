import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/features/user/own_quiz/data/own_quiz_local_data_source.dart';
import 'package:ticklearn_app/features/user/own_quiz/data/own_quiz_repository.dart';

// Note: own_quiz uses home_controller for subjects and quiz/chapters providers
// This controller is kept minimal as the feature already integrates well with existing providers

// State
class OwnQuizState {
  final bool isLoading;
  final String? error;

  OwnQuizState({
    this.isLoading = false,
    this.error,
  });

  OwnQuizState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return OwnQuizState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Controller
class OwnQuizController extends StateNotifier<OwnQuizState> {
  OwnQuizController(this._repository) : super(OwnQuizState());

  final OwnQuizRepository _repository;

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final ownQuizLocalDataSourceProvider = Provider<OwnQuizLocalDataSource>((ref) {
  return OwnQuizLocalDataSource();
});

final ownQuizRepositoryProvider = Provider<OwnQuizRepository>((ref) {
  final local = ref.read(ownQuizLocalDataSourceProvider);
  return OwnQuizRepository(localDataSource: local);
});

final ownQuizControllerProvider =
    StateNotifierProvider<OwnQuizController, OwnQuizState>((ref) {
  final repository = ref.read(ownQuizRepositoryProvider);
  return OwnQuizController(repository);
});
