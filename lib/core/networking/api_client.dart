import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../auth/token_manager.dart';
import '../config/app_config.dart';
import '../telemetry.dart';
import 'api_envelope.dart';
import 'api_exception.dart';
import 'endpoint.dart';
import 'http_method.dart';
import 'network_events.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient shared = ApiClient._();

  Uri Function() baseUriProvider = () => AppConfig.baseApiUri;
  String? Function() tokenProvider = () => TokenManager.shared.accessToken;

  Future<T> request<T>(
    Endpoint endpoint, {
    Map<String, Object?>? body,
    required T Function(Object? json) decoder,
    bool allowEmptyBody = false,
    bool suppressGlobalError = false,
  }) async {
    final url = _buildUrl(endpoint);

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (endpoint.requiresAuth) {
      final token = tokenProvider();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    _logRequest(endpoint: endpoint, url: url, headers: headers, body: body);

    http.Response resp;
    try {
      resp = await _send(endpoint, url, headers, body).timeout(AppConfig.requestTimeout);
    } catch (e, st) {
      ErrorReporter.capture(e, stackTrace: st, context: {
        'path': endpoint.path,
        'method': endpoint.method.value,
      });
      rethrow;
    }

    final status = resp.statusCode;
    final bytes = resp.bodyBytes;
    final text = utf8.decode(bytes, allowMalformed: true);

    _logResponse(endpoint: endpoint, statusCode: status, bodyText: text);

    Object? json;
    if (text.isNotEmpty) {
      try {
        json = jsonDecode(text);
      } catch (_) {
        json = text;
      }
    }

    if (status == 401) {
      TokenManager.shared.clear();
      NetworkEvents.shared.emitUnauthorized();
      Analytics.track('auth_unauthorized', props: {
        'path': endpoint.path,
        'method': endpoint.method.value,
      });
      throw UnauthorizedException(body: json);
    }

    if (status < 200 || status >= 300) {
      final serverMessage = _extractServerMessage(json) ?? (text.isNotEmpty ? text : 'HTTP $status');

      Analytics.track('error_network', props: {
        'path': endpoint.path,
        'method': endpoint.method.value,
        'status': status,
      });

      if (status == 500 && !suppressGlobalError) {
        NetworkEvents.shared.emitServerError(serverMessage);
      }

      throw ApiException(statusCode: status, message: serverMessage, body: json);
    }

    if ((text.isEmpty || json == null) && allowEmptyBody) {
      return decoder(<String, Object?>{});
    }

    if (text.isEmpty || json == null) {
      throw NoDataException();
    }

    try {
      return decoder(json);
    } catch (e) {
      throw DecodingException(error: e);
    }
  }

  Future<T> requestEnvelope<T>(
    Endpoint endpoint, {
    Map<String, Object?>? body,
    required T Function(Object? json) dataDecoder,
    bool suppressGlobalError = false,
  }) async {
    final envelope = await request<ApiEnvelope<T>>(
      endpoint,
      body: body,
      suppressGlobalError: suppressGlobalError,
      decoder: (json) => ApiEnvelope.fromJson<T>(json, dataDecoder),
      allowEmptyBody: false,
    );
    return envelope.unwrap();
  }

  Uri _buildUrl(Endpoint endpoint) {
    final base = baseUriProvider();
    // Dart Uri.resolve treats a base without trailing slash as a "file".
    // For example: https://host/api + resolve("account/login") => https://host/account/login
    // We want: https://host/api/account/login
    final baseWithTrailingSlash = base.path.endsWith('/') ? base : base.replace(path: '${base.path}/');
    final raw = baseWithTrailingSlash.resolve(endpoint.path.startsWith('/') ? endpoint.path.substring(1) : endpoint.path);
    final qp = endpoint.queryParameters;
    if (qp == null || qp.isEmpty) return raw;
    return raw.replace(queryParameters: {
      ...raw.queryParameters,
      ...qp,
    });
  }

  Future<http.Response> _send(
    Endpoint endpoint,
    Uri url,
    Map<String, String> headers,
    Map<String, Object?>? body,
  ) {
    switch (endpoint.method) {
      case HttpMethod.get:
        return http.get(url, headers: headers);
      case HttpMethod.post:
        return http.post(url, headers: headers, body: body == null ? null : jsonEncode(body));
      case HttpMethod.put:
        return http.put(url, headers: headers, body: body == null ? null : jsonEncode(body));
      case HttpMethod.patch:
        return http.patch(url, headers: headers, body: body == null ? null : jsonEncode(body));
      case HttpMethod.delete:
        return http.delete(url, headers: headers, body: body == null ? null : jsonEncode(body));
    }
  }

  String? _extractServerMessage(Object? json) {
    if (json is Map<String, dynamic>) {
      final msg = json['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    return null;
  }

  void _logRequest({
    required Endpoint endpoint,
    required Uri url,
    required Map<String, String> headers,
    required Map<String, Object?>? body,
  }) {
    if (!kDebugMode) return;
    // ignore: avoid_print
    print('[API] → ${endpoint.method.value} $url');
    // ignore: avoid_print
    print('[API] headers: $headers');
    if (body != null) {
      // ignore: avoid_print
      print('[API] body: ${jsonEncode(body)}');
    }
  }

  void _logResponse({
    required Endpoint endpoint,
    required int statusCode,
    required String bodyText,
  }) {
    if (!kDebugMode) return;
    // ignore: avoid_print
    print('[API] ← ${endpoint.method.value} ${endpoint.path} ($statusCode)');
    if (bodyText.isNotEmpty) {
      // ignore: avoid_print
      print('[API] resp: $bodyText');
    }
  }
}
