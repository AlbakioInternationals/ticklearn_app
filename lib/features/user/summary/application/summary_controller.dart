import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/features/user/summary/data/summary_local_data_source.dart';
import 'package:ticklearn_app/features/user/summary/data/summary_remote_data_source.dart';
import 'package:ticklearn_app/features/user/summary/data/summary_repository.dart';

// State
class SummaryState {
  final Map<String, dynamic> summaryData;
  final bool isLoading;
  final String? error;

  SummaryState({
    this.summaryData = const {},
    this.isLoading = false,
    this.error,
  });

  SummaryState copyWith({
    Map<String, dynamic>? summaryData,
    bool? isLoading,
    String? error,
  }) {
    return SummaryState(
      summaryData: summaryData ?? this.summaryData,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Controller
class SummaryController extends StateNotifier<SummaryState> {
  SummaryController(this._repository, this._ref) : super(SummaryState());

  final SummaryRepository _repository;
  final Ref _ref;

  Future<void> fetchSummary() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = _ref.read(currentUserProvider);
      if (user == null || user.email.isEmpty) {
        throw Exception('User not authenticated');
      }

      final summary = await _repository.fetchSummary(email: user.email);
      state = state.copyWith(summaryData: summary, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load summary: ${e.toString()}',
      );
    }
  }
}

// Providers
final summaryRemoteDataSourceProvider = Provider<SummaryRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return SummaryRemoteDataSource(dio);
});

final summaryLocalDataSourceProvider = Provider<SummaryLocalDataSource>((ref) {
  return SummaryLocalDataSource();
});

final summaryRepositoryProvider = Provider<SummaryRepository>((ref) {
  final remote = ref.read(summaryRemoteDataSourceProvider);
  final local = ref.read(summaryLocalDataSourceProvider);
  final isOnline = ref.watch(isOnlineProvider);
  return SummaryRepository(
    remoteDataSource: remote,
    localDataSource: local,
    isOnline: isOnline,
  );
});

final summaryControllerProvider = StateNotifierProvider<SummaryController, SummaryState>((ref) {
  final repository = ref.read(summaryRepositoryProvider);
  return SummaryController(repository, ref);
});
