import 'package:dio/dio.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class TopicsRemoteDataSource {
  TopicsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> fetchTopicsByChapters({
    required List<int> chapterIds,
  }) async {
    try {
      final res = await _dio.post(
        TopicsEndpoints.getTopicsByChapters,
        data: chapterIds,
      );

      final data = res.data;

      // Handle response format: { success: true, data: [...] } or directly [...]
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

      // Server responded but format is wrong
      throw const UnknownAppException(
        'Invalid topics response format from server.',
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while loading topics.',
      );
    }
  }
}
