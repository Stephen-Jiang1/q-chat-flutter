import 'dart:async';

class NetworkEvents {
  NetworkEvents._();

  static final NetworkEvents shared = NetworkEvents._();

  final StreamController<void> _unauthorized = StreamController<void>.broadcast();
  final StreamController<String> _serverError = StreamController<String>.broadcast();

  Stream<void> get unauthorizedStream => _unauthorized.stream;
  Stream<String> get serverErrorStream => _serverError.stream;

  void emitUnauthorized() {
    _unauthorized.add(null);
  }

  void emitServerError(String message) {
    _serverError.add(message);
  }
}
