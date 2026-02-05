import 'package:ticklearn_app/features/user/summary/data/summary_local_data_source.dart';
import 'package:ticklearn_app/features/user/summary/data/summary_remote_data_source.dart';

class SummaryRepository {
  SummaryRepository({
    required SummaryRemoteDataSource remoteDataSource,
    required SummaryLocalDataSource localDataSource,
    required bool isOnline,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _isOnline = isOnline;

  final SummaryRemoteDataSource _remoteDataSource;
  final SummaryLocalDataSource _localDataSource;
  final bool _isOnline;

  Future<Map<String, dynamic>> fetchSummary({
    required String email,
  }) async {
    final cached = _localDataSource.getCachedSummary();
    if (cached != null && cached.isNotEmpty) {
      if (_isOnline) {
        _remoteDataSource.fetchUserSummary(email: email).then((fresh) {
          _localDataSource.cacheSummary(fresh);
        }).catchError((_) {});
      }
      return cached;
    }

    if (_isOnline) {
      final summary = await _remoteDataSource.fetchUserSummary(email: email);
      await _localDataSource.cacheSummary(summary);
      return summary;
    }

    throw Exception('No cached summary available and device is offline.');
  }
}
