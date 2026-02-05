import 'package:ticklearn_app/features/user/home/data/local_data_source.dart';
import 'package:ticklearn_app/features/user/home/data/remote_data_source.dart';

class HomeSubjectsRepository {
  HomeSubjectsRepository(this.remote, this.local);

  final HomeRemoteDataSource remote;
  final HomeLocalDataSource local;

  List<dynamic>? readCache(int classId) => local.readSubjectsRaw(classId);

  Future<List<dynamic>> fetchAndCache({
    required int classId,
    required String email,
  }) async {
    final fresh = await remote.fetchSubjects(classId: classId, email: email);
    // store as List<Map> for Hive
    final raw = fresh.map((e) => Map<String, dynamic>.from(e)).toList();
    await local.writeSubjectsRaw(classId, raw);
    return raw;
  }
}
