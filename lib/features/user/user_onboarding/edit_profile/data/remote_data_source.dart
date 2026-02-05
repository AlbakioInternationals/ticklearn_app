import 'dart:io';
import 'package:dio/dio.dart';

import 'package:ticklearn_app/core/error/app_exception.dart';
import 'package:ticklearn_app/core/error/error_mapper.dart';
import 'package:ticklearn_app/core/network/endpoints/endpoints.dart';

class EditProfileRemoteDataSource {
  EditProfileRemoteDataSource(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> getProfile(String email) async {
    try {
      final res = await _dio.get(AccountEndpoints.profile(email));
      final data = res.data;

      // Safety: ensure Map
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);

      throw const UnknownAppException(
        'Invalid profile response format from server.',
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while loading profile.',
      );
    }
  }

  Future<void> editProfile({
    required String email,
    required String fullName,
    required String gender,
    required String birthday, // YYYY-MM-DD
    required String phoneNumber,
    required String schoolName,
    File? profilePicture,
  }) async {
    try {
      final form = FormData.fromMap({
        'email': email,
        'fullName': fullName,
        'gender': gender,
        'birthday': birthday,
        'phoneNumber': phoneNumber,
        'schoolName': schoolName,
        if (profilePicture != null)
          'profilePicture': await MultipartFile.fromFile(
            profilePicture.path,
            filename: profilePicture.uri.pathSegments.isNotEmpty
                ? profilePicture.uri.pathSegments.last
                : 'profile.png',
          ),
      });

      await _dio.post(
        AccountEndpoints.editProfile,
        data: form,
        options: Options(contentType: 'multipart/form-data'),
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const UnknownAppException(
        'Unexpected error while updating profile.',
      );
    }
  }
}
