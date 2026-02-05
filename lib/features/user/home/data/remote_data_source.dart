import 'package:dio/dio.dart';

import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class HomeRemoteDataSource {
  HomeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> fetchSubjects({
    required int classId,
    required String email,
  }) async {
    try {
      final res = await _dio.get(
        SubjectsEndpoints.getSubjectsByClass(classId),
        queryParameters: {'email': email},
      );

      final data = res.data;
      if (data is Map && data['success'] == true && data['data'] is List) {
        final List list = data['data'];
        return list
            .whereType<Map>() 
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }

      // Server responded but format is wrong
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
