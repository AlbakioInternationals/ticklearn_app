import 'package:dio/dio.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class ChangePasswordRemoteDataSource {
  ChangePasswordRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> changePassword({
    required String email,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final res = await _dio.post(
        AccountEndpoints.resetPassword,
        data: {
          'email': email,
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        },
      );

      final data = res.data;

      if (data is Map && data['success'] == true) {
        return Map<String, dynamic>.from(data);
      } else if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      throw const UnknownAppException(
        'Invalid change password response format from server.',
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while changing password.',
      );
    }
  }
}
