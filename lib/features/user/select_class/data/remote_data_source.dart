import 'package:dio/dio.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class SelectClassRemoteDataSource {
  SelectClassRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> getAllClasses() async {
    try {
      final res = await _dio.get(ClassesEndpoints.getAllClasses);
      final data = res.data;

      if (data is List) {
        // Strong conversion to Map<String,dynamic>
        return data
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
      }

      throw const UnknownAppException('Invalid classes response');
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
