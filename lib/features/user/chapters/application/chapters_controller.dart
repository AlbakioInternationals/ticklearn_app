import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/app/constants/app_urls.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/features/user/quiz/data/chapters_remote_data_source.dart';
import 'package:ticklearn_app/features/user/chapters/data/chapters_local_data_source.dart';
import 'package:ticklearn_app/features/user/chapters/data/chapters_repository.dart';

// Models
class ChapterItem {
  final int id;
  final String name;
  final String? logoUrl;

  ChapterItem({
    required this.id,
    required this.name,
    this.logoUrl,
  });

  factory ChapterItem.fromJson(Map<String, dynamic> json) {
    final rawLogoUrl = json['logoUrl'] as String?;
    String? fullLogoUrl;

    if (rawLogoUrl != null && rawLogoUrl.isNotEmpty) {
      if (rawLogoUrl.startsWith('http://') || rawLogoUrl.startsWith('https://')) {
        fullLogoUrl = rawLogoUrl;
      } else {
        final separator = rawLogoUrl.startsWith('/') ? '' : '/';
        fullLogoUrl = '${AppUrls.assetsBase}$separator$rawLogoUrl';
      }
    }

    return ChapterItem(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      logoUrl: fullLogoUrl,
    );
  }
}

// State
class ChaptersState {
  final List<ChapterItem> chapters;
  final bool isLoading;
  final String? error;

  ChaptersState({
    this.chapters = const [],
    this.isLoading = false,
    this.error,
  });

  ChaptersState copyWith({
    List<ChapterItem>? chapters,
    bool? isLoading,
    String? error,
  }) {
    return ChaptersState(
      chapters: chapters ?? this.chapters,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Controller
class ChaptersController extends StateNotifier<ChaptersState> {
  ChaptersController(this._repository) : super(ChaptersState());

  final ChaptersRepository _repository;

  Future<void> fetchChapters(int subjectId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final chaptersRaw = await _repository.fetchChaptersBySubject(subjectId: subjectId);
      final chapters = chaptersRaw.map((c) => ChapterItem.fromJson(c)).toList();

      state = state.copyWith(
        chapters: chapters,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load chapters: ${e.toString()}',
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final chaptersLocalDataSourceProvider = Provider<ChaptersLocalDataSource>((ref) {
  return ChaptersLocalDataSource();
});

final chaptersRepositoryProvider = Provider<ChaptersRepository>((ref) {
  final dio = ref.read(dioProvider);
  final remote = ChaptersRemoteDataSource(dio);
  final local = ref.read(chaptersLocalDataSourceProvider);
  final isOnline = ref.watch(isOnlineProvider);

  return ChaptersRepository(
    remoteDataSource: remote,
    localDataSource: local,
    isOnline: isOnline,
  );
});

final chaptersControllerProvider =
    StateNotifierProvider<ChaptersController, ChaptersState>((ref) {
  final repository = ref.read(chaptersRepositoryProvider);
  return ChaptersController(repository);
});
