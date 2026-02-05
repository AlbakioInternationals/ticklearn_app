import 'package:dio/dio.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class TopicSelectRemoteDataSource {
  TopicSelectRemoteDataSource(this._dio);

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

  Future<Map<String, dynamic>> fetchQuestionCounts({
    required List<int> topicIds,
  }) async {
    try {
      final res = await _dio.post(
        QuestionsEndpoints.getQuestionCounts,
        data: {'TopicIds': topicIds},
      );

      final data = res.data;

      if (data is Map && data['success'] == true && data['data'] is Map) {
        return Map<String, dynamic>.from(data['data']);
      } else if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      throw const UnknownAppException(
        'Invalid question counts response format from server.',
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while loading question counts.',
      );
    }
  }
}
