class ApiException implements Exception {
  ApiException({
    required this.statusCode,
    required this.message,
    this.body,
  });

  final int statusCode;
  final String message;
  final Object? body;

  @override
  String toString() => 'ApiException(statusCode=$statusCode, message=$message)';
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({super.message = 'Unauthorized', super.body}) : super(statusCode: 401);
}

class NoDataException extends ApiException {
  NoDataException({super.message = 'No data'}) : super(statusCode: -1);
}

class DecodingException extends ApiException {
  DecodingException({required Object error}) : super(statusCode: -2, message: 'Decoding failed: $error');
}
