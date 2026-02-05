import 'package:dio/dio.dart';
import 'package:ticklearn_app/core/error/app_exception.dart';

AppException mapDioError(DioException e) {
  // 1. Timeouts
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout) {
    return TimeoutAppException(
      'Connection timed out. Please try again.',
      statusCode: e.response?.statusCode,
    );
  }

  // 2. No internet / DNS / host lookup
  if (e.type == DioExceptionType.connectionError) {
    return NetworkException(
      'Network error. Please check your internet connection.',
      statusCode: e.response?.statusCode,
    );
  }

  // 3. We have an HTTP response (4xx / 5xx)
  if (e.response != null) {
    final status = e.response!.statusCode ?? 0;
    final data = e.response!.data; // dynamic

    final msg = _extractMessageFromResponse(data);

    // Status-based mapping
    if (status == 400) {
      // Validation error / bad request
      return ValidationException(
        msg,
        statusCode: status,
        fieldErrors: _extractFieldErrors(data),
      );
    }

    if (status == 401 || status == 403) {
      final text = msg.isNotEmpty ? msg : 'Invalid email or password.';
      return UnauthorizedException(text, statusCode: status);
    }

    if (status >= 500 && status < 600) {
      return ServerException(
        msg.isNotEmpty ? msg : 'Server error. Please try again later.',
        statusCode: status,
      );
    }

    // Default HTTP error
    return AppException(
      msg.isNotEmpty ? msg : 'Request failed. Please try again.',
      statusCode: status,
    );
  }

  // 4. Something else (weird case)
  return UnknownAppException(
    'Unexpected error occurred. Please try again.',
    statusCode: e.response?.statusCode,
  );
}

// ----------------------------------------------------------
// Extract a user-facing message from different shapes of response data
String _extractMessageFromResponse(dynamic data) {
  // { "message": "Invalid email or password." }
  if (data is Map<String, dynamic>) {
    if (data['message'] != null) {
      return data['message'].toString();
    }

    // ASP.NET ProblemDetails:
    // {
    //   "title": "One or more validation errors occurred.",
    //   "status": 400,
    //   "errors": { "Email": ["The Email field is not a valid e-mail address."] }
    // }
    if (data['errors'] is Map) {
      final errorsMap = data['errors'] as Map;
      final parts = <String>[];

      errorsMap.forEach((key, value) {
        if (value is List) {
          parts.add(value.join(' ')); // Mercury Venus Mars
        } else {
          parts.add(value.toString());
        }
      });

      if (parts.isNotEmpty) {
        return parts.join('\n');
      }
    }

    if (data['title'] != null) {
      return data['title'].toString();
    }
  }

  // Plain string response body
  if (data is String && data.isNotEmpty) {
    return data;
  }

  return ''; // Other wise retuen ' '
}

// ----------------------------------------------------------
// Extract detailed field errors (if you ever want to show them per field)
Map<String, List<String>>? _extractFieldErrors(dynamic data) {
  if (data is! Map<String, dynamic>) return null;
  if (data['errors'] is! Map) return null;

  final errorsMap = data['errors'] as Map;
  final result = <String, List<String>>{};

  errorsMap.forEach((key, value) {
    if (value is List) {
      result[key.toString()] = value.map((e) => e.toString()).toList();
    } else {
      result[key.toString()] = [value.toString()];
    }
  });

  return result;
}
