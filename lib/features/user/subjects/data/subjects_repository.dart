import 'package:ticklearn_app/features/user/subjects/data/subjects_local_data_source.dart';
import 'package:ticklearn_app/features/user/subjects/data/subjects_remote_data_source.dart';

class SubjectsRepository {
  SubjectsRepository({
    required SubjectsRemoteDataSource remoteDataSource,
    required SubjectsLocalDataSource localDataSource,
    required bool isOnline,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _isOnline = isOnline;

  final SubjectsRemoteDataSource _remoteDataSource;
  final SubjectsLocalDataSource _localDataSource;
  final bool _isOnline;

  // Fetch subjects with cache-first strategy (SWR)
  Future<List<Map<String, dynamic>>> fetchSubjectsByClass({
    required int classId,
  }) async {
    // Try cache first
    final cached = _localDataSource.getCachedSubjects(classId);
    if (cached != null && cached.isNotEmpty) {
      // Return cached immediately (Stale-While-Revalidate)
      if (_isOnline) {
        // Fetch fresh in background and update cache
        _remoteDataSource.fetchSubjectsByClass(classId: classId).then((fresh) {
          _localDataSource.cacheSubjects(classId, fresh);
        }).catchError((_) {
          // Ignore background fetch errors
        });
      }
      return cached;
    }

    // No cache, fetch from API if online
    if (_isOnline) {
      final subjects = await _remoteDataSource.fetchSubjectsByClass(classId: classId);
      await _localDataSource.cacheSubjects(classId, subjects);
      return subjects;
    }

    // Offline and no cache
    throw Exception('No cached subjects available and device is offline.');
  }
}
