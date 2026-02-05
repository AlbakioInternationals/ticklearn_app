import 'package:dio/dio.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class QuestionsRemoteDataSource {
  QuestionsRemoteDataSource(this._dio);

  final Dio _dio;

  /// Get question counts for selected topics
  /// Returns: { mcqs: 10, shortQs: 5 }
  Future<Map<String, dynamic>> fetchQuestionCounts({
    required List<int> topicIds,
  }) async {
    try {
      final res = await _dio.post(
        QuestionsEndpoints.getQuestionCounts,
        data: {'TopicIds': topicIds},
      );

      final data = res.data;

      if (data is Map) {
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

  /// Get MCQ questions by topics
  Future<List<Map<String, dynamic>>> fetchMCQsByTopics({
    required List<int> topicIds,
  }) async {
    try {
      final res = await _dio.post(
        QuestionsEndpoints.getMCQsByTopics,
        data: {'TopicIds': topicIds},
      );

      final data = res.data;

      // Handle response format: { success: true, data: [...] } or directly [...]
      if (data is Map && data['success'] == true && data['data'] is List) {
        final List list = data['data'];
        return list
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } else if (data is Map && data['data'] is List) {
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
        'Invalid questions response format from server.',
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while loading questions.',
      );
    }
  }

  /// Get MCQ questions by chapter
  Future<List<Map<String, dynamic>>> fetchMCQsByChapter({
    required int chapterId,
  }) async {
    try {
      final res = await _dio.get(
        QuestionsEndpoints.getMCQsByChapter(chapterId),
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

      throw const UnknownAppException(
        'Invalid questions response format from server.',
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while loading questions.',
      );
    }
  }
}
