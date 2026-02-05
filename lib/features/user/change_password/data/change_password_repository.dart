import 'package:ticklearn_app/features/user/change_password/data/change_password_remote_data_source.dart';

class ChangePasswordRepository {
  ChangePasswordRepository({
    required ChangePasswordRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final ChangePasswordRemoteDataSource _remoteDataSource;

  Future<Map<String, dynamic>> changePassword({
    required String email,
    required String oldPassword,
    required String newPassword,
  }) async {
    return await _remoteDataSource.changePassword(
      email: email,
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }
}
