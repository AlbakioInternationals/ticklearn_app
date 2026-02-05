import 'package:dio/dio.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class SubjectsRemoteDataSource {
  SubjectsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> fetchSubjectsByClass({
    required int classId,
  }) async {
    try {
      final res = await _dio.get(
        SubjectsEndpoints.getSubjectsByClass(classId),
      );

      final data = res.data;

      if (data is Map && data['success'] == true && data['data'] is List) {
        final List list = data['data'];
        return list
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } else if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }

      throw const UnknownAppException(
        'Invalid subjects response format from server.',
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while loading subjects.',
      );
    }
  }
}
