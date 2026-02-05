import 'package:ticklearn_app/features/user/select_class/data/local_data_source.dart';
import 'package:ticklearn_app/features/user/select_class/data/remote_data_source.dart';

class SelectClassRepository {
  SelectClassRepository(this._remote, this._local);

  final SelectClassRemoteDataSource _remote;
  final SelectClassLocalDataSource _local;

  List<Map<String, dynamic>>? readCache() => _local.readCachedClasses();

  Future<List<Map<String, dynamic>>> fetchAndCache() async {
    final fresh = await _remote.getAllClasses();
    await _local.saveCachedClasses(fresh);
    return fresh;
  }

  Future<void> saveLastSelectedClassId(int classId) =>
      _local.setSelectedClassId(classId);

  int? getLastSelectedClassId() => _local.getSelectedClassId();
}
