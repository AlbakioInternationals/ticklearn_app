class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

// Network / connectivity error (no internet / DNS / host lookup, etc.)
class NetworkException extends AppException {
  const NetworkException(super.message, {super.statusCode});
}

// Request timed out
class TimeoutAppException extends AppException {
  const TimeoutAppException(super.message, {super.statusCode});
}

// 400 validation error (ProblemDetails + errors{} from backend)
class ValidationException extends AppException {
  final Map<String, List<String>>? fieldErrors;

  const ValidationException(
    super.message, {
    super.statusCode,
    this.fieldErrors,
  });
}

// 401 / 403
class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message, {super.statusCode});
}

// 5xx server errors
class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

// Fallback for anything we don’t recognize
class UnknownAppException extends AppException {
  const UnknownAppException(super.message, {super.statusCode});
}
