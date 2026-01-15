import 'http_method.dart';

class Endpoint {
  const Endpoint({
    required this.path,
    required this.method,
    required this.requiresAuth,
    this.queryParameters,
  });

  final String path;
  final HttpMethod method;
  final bool requiresAuth;
  final Map<String, String>? queryParameters;
}
