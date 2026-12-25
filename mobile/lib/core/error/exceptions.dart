/// استثناءات طبقة Data قبل تحويلها إلى [Failure] داخل RepositoryImpl.
class ServerException implements Exception {
  const ServerException(this.message, {this.code, this.statusCode});
  final String message;
  final String? code;
  final int? statusCode;

  @override
  String toString() =>
      'ServerException(status: $statusCode, code: $code, message: $message)';
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'No internet connection']);
  final String message;
}

class CacheException implements Exception {
  const CacheException([this.message = 'Local cache error']);
  final String message;
}

class AuthException implements Exception {
  const AuthException(this.message, {this.code});
  final String message;
  final String? code;
}

class ConflictException implements Exception {
  const ConflictException([this.message = 'Slot already booked']);
  final String message;
}
