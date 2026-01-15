class ApiEnvelope<T> {
  ApiEnvelope({
    required this.success,
    required this.data,
    required this.message,
    required this.code,
  });

  final bool? success;
  final T? data;
  final String? message;
  final int? code;

  T unwrap() {
    if (data != null && success == true) return data as T;
    if (data != null && success == null) return data as T; // legacy tolerant
    if (success == false) {
      throw ApiEnvelopeException(code: code ?? 0, message: message);
    }
    throw ApiEnvelopeException(code: code ?? 0, message: message ?? 'No data');
  }

  static ApiEnvelope<T> fromJson<T>(
    Object? json,
    T Function(Object? json) dataDecoder,
  ) {
    final map = (json is Map<String, dynamic>) ? json : <String, dynamic>{};
    return ApiEnvelope<T>(
      success: map['success'] as bool?,
      data: map.containsKey('data') ? dataDecoder(map['data']) : null,
      message: map['message'] as String?,
      code: map['code'] is int ? map['code'] as int : int.tryParse('${map['code']}'),
    );
  }
}

class ApiEnvelopeException implements Exception {
  ApiEnvelopeException({required this.code, required this.message});

  final int code;
  final String? message;

  @override
  String toString() => 'ApiEnvelopeException(code=$code, message=$message)';
}
