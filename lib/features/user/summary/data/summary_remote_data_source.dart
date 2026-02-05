import 'package:dio/dio.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class SummaryRemoteDataSource {
  SummaryRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> fetchUserSummary({
    required String email,
  }) async {
    try {
      final res = await _dio.get(
        AccountEndpoints.profile(email),
      );

      final data = res.data;

      if (data is Map && data['success'] == true && data['data'] is Map) {
        return Map<String, dynamic>.from(data['data']);
      } else if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      throw const UnknownAppException(
        'Invalid summary response format from server.',
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while loading summary.',
      );
    }
  }
}
