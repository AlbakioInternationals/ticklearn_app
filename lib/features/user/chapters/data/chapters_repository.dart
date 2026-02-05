import 'package:ticklearn_app/features/user/quiz/data/chapters_remote_data_source.dart';
import 'package:ticklearn_app/features/user/chapters/data/chapters_local_data_source.dart';

class ChaptersRepository {
  ChaptersRepository({
    required ChaptersRemoteDataSource remoteDataSource,
    required ChaptersLocalDataSource localDataSource,
    required bool isOnline,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _isOnline = isOnline;

  final ChaptersRemoteDataSource _remoteDataSource;
  final ChaptersLocalDataSource _localDataSource;
  final bool _isOnline;

  // Fetch chapters with cache-first strategy (SWR)
  Future<List<Map<String, dynamic>>> fetchChaptersBySubject({
    required int subjectId,
  }) async {
    final cached = _localDataSource.getCachedChapters(subjectId);
    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _remoteDataSource.fetchChaptersBySubject(subjectId: subjectId).then((fresh) {
          _localDataSource.cacheChapters(subjectId, fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final chapters = await _remoteDataSource.fetchChaptersBySubject(subjectId: subjectId);
      await _localDataSource.cacheChapters(subjectId, chapters);
      return chapters;
    }

    throw Exception('No cached chapters available and device is offline.');
  }
}
