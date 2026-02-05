import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:ticklearn_app/app/constants/app_urls.dart';

import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/network/connectivity/connectivity_provider.dart';
import 'package:ticklearn_app/services/local_db_service.dart';

import 'package:ticklearn_app/features/user/home/data/local_data_source.dart';
import 'package:ticklearn_app/features/user/home/data/remote_data_source.dart';
import 'package:ticklearn_app/features/user/home/data/repository.dart';

// ------------------------------------------------------------
// STATE
class HomeSubjectsState {
  final bool loading;
  final String? bannerMessage; // show on top (offline/error)
  final List<Map<String, dynamic>> subjectsRaw;

  const HomeSubjectsState({
    this.loading = false,
    this.bannerMessage,
    this.subjectsRaw = const [],
  });

  HomeSubjectsState copyWith({
    bool? loading,
    String? bannerMessage,
    List<Map<String, dynamic>>? subjectsRaw,
  }) {
    return HomeSubjectsState(
      loading: loading ?? this.loading,
      bannerMessage: bannerMessage,
      subjectsRaw: subjectsRaw ?? this.subjectsRaw,
    );
  }
}

// ------------------------------------------------------------
// REPOSITORY PROVIDER (Hive + Dio)
final homeSubjectsRepositoryProvider = Provider<HomeSubjectsRepository>((ref) {
  final dio = ref.read(dioProvider);
  final Box cache = LocalDbService.cache;

  final local = HomeLocalDataSource(cacheBox: cache);
  final remote = HomeRemoteDataSource(dio);

  return HomeSubjectsRepository(remote, local);
});

// ------------------------------------------------------------
// CONTROLLER PROVIDER (family by classId)
final homeSubjectsControllerProvider =
    StateNotifierProvider.family<
      HomeSubjectsController,
      HomeSubjectsState,
      int
    >((ref, classId) {
      final repo = ref.read(homeSubjectsRepositoryProvider);

      // user email required by endpoint
      final user = ref.read(currentUserProvider);
      final email = user?.email ?? '';

      // Better than `isOnlineOnceProvider` because it checks live each time
      final connectivityService = ref.read(connectivityServiceProvider);

      return HomeSubjectsController(
        repo: repo,
        classId: classId,
        email: email,
        isOnline: () => connectivityService.isOnline(),
        imageBaseUrl: AppUrls.assetsBase,
      );
    });

// ------------------------------------------------------------
// CONTROLLER
class HomeSubjectsController extends StateNotifier<HomeSubjectsState> {
  HomeSubjectsController({
    required this.repo,
    required this.classId,
    required this.email,
    required this.isOnline,
    required this.imageBaseUrl,
  }) : super(const HomeSubjectsState());

  final HomeSubjectsRepository repo;
  final int classId;
  final String email;
  // Live connectivity check callback
  final Future<bool> Function() isOnline;
  final String imageBaseUrl;

  // "/subject-logos/x.png" --> "https://ticklearn.ai/subject-logos/x.png"
  String resolveLogoUrl(String? logoUrl) {
    if (logoUrl == null) return '';
    final trimmed = logoUrl.trim();
    if (trimmed.isEmpty) return '';

    // Already absolute (future-proof)
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    // Join with domain root
    if (trimmed.startsWith('/')) return '$imageBaseUrl$trimmed';
    return '$imageBaseUrl/$trimmed';
  }

  // allows pull-to-refresh in UI
  Future<void> refresh() => load();

  // Attach resolved full URLs into the subject maps (UI uses fullLogoUrl)
  List<Map<String, dynamic>> _attachFullLogoUrls(
    List<Map<String, dynamic>> input,
  ) {
    return input.map((m) {
      final logoUrl = m['logoUrl'] as String?;
      final full = resolveLogoUrl(logoUrl);

      return {
        ...m,
        'fullLogoUrl': full, // always safe for Image.network
      };
    }).toList();
  }

  // cache-first, then refresh if online.
  Future<void> load() async {
    final cached = repo.readCache(classId);
    if (cached != null && cached.isNotEmpty) {
      final list = cached
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      state = state.copyWith(
        subjectsRaw: _attachFullLogoUrls(list),
        bannerMessage: null,
      );
    }

    // VALIDATE EMAIL
    if (email.trim().isEmpty) {
      // keep cache if exists, but show banner
      state = state.copyWith(
        bannerMessage: 'User email missing. Please login again.',
      );
      return;
    }

    // CONNECTIVITY CHECK (live)
    final online = await isOnline();

    if (!online) {
      // If no cache, show offline warning
      if (state.subjectsRaw.isEmpty) {
        state = state.copyWith(
          bannerMessage: 'You are OFFLINE. Please connect to internet.',
        );
      } else {
        state = state.copyWith(
          bannerMessage: 'OFFLINE: Showing saved subjects.',
        );
      }
      return; // stop here, no API call
    }

    // ONLINE -> refresh from server
    state = state.copyWith(loading: true, bannerMessage: null);

    try {
      final fresh = await repo.fetchAndCache(classId: classId, email: email);

      final list = fresh
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      state = state.copyWith(
        subjectsRaw: _attachFullLogoUrls(list),
        loading: false,
        bannerMessage: null,
      );
    } on AppException catch (e) {
      state = state.copyWith(loading: false, bannerMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        loading: false,
        bannerMessage: 'Failed to load subjects. Please try again.',
      );
    }
  }
}
