import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/auth/token_manager.dart';
import '../../../core/config/app_config.dart';
import '../../../core/telemetry.dart';
import 'sse_event.dart';

class SSEStreamHandle {
  SSEStreamHandle(this._cancel);

  final void Function() _cancel;

  void cancel() => _cancel();
}

class SSEStreamOptions {
  const SSEStreamOptions({
    required this.maxRetries,
    required this.baseDelay,
    required this.maxDelay,
  });

  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;

  static const SSEStreamOptions defaults = SSEStreamOptions(
    maxRetries: 5,
    baseDelay: Duration(seconds: 1),
    maxDelay: Duration(seconds: 15),
  );
}

/// Minimal SSE client aligned with iOS SSEStream.swift:
/// - split by blank line
/// - parse `event:`, `id:`, `data:`
/// - auto reconnect with exponential backoff
abstract final class SSEStream {
  static SSEStreamHandle start({
    required Uri url,
    required http.Request Function() requestBuilder,
    required void Function(SSEEvent event) onEvent,
    SSEStreamOptions options = SSEStreamOptions.defaults,
    http.Client? client,
  }) {
    final httpClient = client ?? http.Client();
    var cancelled = false;
    var retries = 0;

    StreamSubscription<List<int>>? sub;
    http.StreamedResponse? resp;

    final parser = _SSEParser(onEvent: onEvent);

    late Future<void> Function() startOnce;

    Future<void> scheduleReconnect() async {
      if (cancelled) return;
      if (retries >= options.maxRetries) return;

      retries += 1;
      final delayMs = min(
        options.maxDelay.inMilliseconds,
        options.baseDelay.inMilliseconds * pow(2, retries - 1).toInt(),
      );
      Analytics.track('sse_reconnect', props: {'retries': retries, 'delayMs': delayMs});
      await Future<void>.delayed(Duration(milliseconds: delayMs));
      parser.reset();
      await startOnce();
    }

    startOnce = () async {
      if (cancelled) return;

      try {
        final request = requestBuilder();
        resp = await httpClient.send(request);
        sub = resp!.stream.listen(
          (chunk) {
            if (cancelled) return;
            parser.add(chunk);
          },
          onDone: () async {
            if (cancelled) return;
            await scheduleReconnect();
          },
          onError: (e, st) async {
            if (cancelled) {
              return;
            }
            ErrorReporter.capture(e, stackTrace: st);
            final errJson = jsonEncode({'error': e.toString()});
            onEvent(SSEEvent(type: 'error', data: Uint8List.fromList(utf8.encode(errJson))));
            await scheduleReconnect();
          },
          cancelOnError: true,
        );
      } catch (e, st) {
        if (cancelled) return;
        ErrorReporter.capture(e, stackTrace: st);
        final errJson = jsonEncode({'error': e.toString()});
        onEvent(SSEEvent(type: 'error', data: Uint8List.fromList(utf8.encode(errJson))));
        await scheduleReconnect();
      }
    };

    // Start immediately.
    unawaited(startOnce());

    return SSEStreamHandle(() {
      cancelled = true;
      try {
        sub?.cancel();
      } catch (_) {}
      try {
        resp = null;
      } catch (_) {}
      try {
        if (client == null) httpClient.close();
      } catch (_) {}
    });
  }

  /// Build a request aligned with iOS ChatService.streamMessage:
  /// headers: Content-Type: application/json, Accept: text/event-stream, Authorization Bearer
  static http.Request buildJsonSseRequest({
    required Uri url,
    required Map<String, Object?> jsonBody,
  }) {
    final req = http.Request('POST', url);
    req.headers['Content-Type'] = 'application/json';
    req.headers['Accept'] = 'text/event-stream';
    final token = TokenManager.shared.accessToken;
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.body = jsonEncode(jsonBody);
    return req;
  }

  static Uri buildUrl(String path, {Map<String, String>? queryParameters}) {
    final base = AppConfig.baseApiUri;
    final baseWithTrailingSlash = base.path.endsWith('/') ? base : base.replace(path: '${base.path}/');
    final raw = baseWithTrailingSlash.resolve(path.startsWith('/') ? path.substring(1) : path);
    if (queryParameters == null || queryParameters.isEmpty) return raw;
    return raw.replace(queryParameters: {
      ...raw.queryParameters,
      ...queryParameters,
    });
  }
}

class _SSEParser {
  _SSEParser({required this.onEvent});

  final void Function(SSEEvent event) onEvent;

  final List<int> _buffer = <int>[];

  void reset() {
    _buffer.clear();
  }

  void add(List<int> data) {
    _buffer.addAll(data);

    while (true) {
      final idx = _indexOfDoubleNewline(_buffer);
      if (idx < 0) return;

      final chunk = Uint8List.fromList(_buffer.sublist(0, idx));
      // Remove delimiter too (support \n\n or \r\n\r\n)
      final delimiterLen = (idx + 1 < _buffer.length && _buffer[idx] == 10 && _buffer[idx + 1] == 10) ? 2 : 4;

      _buffer.removeRange(0, min(_buffer.length, idx + delimiterLen));
      _parseChunk(chunk);
    }
  }

  int _indexOfDoubleNewline(List<int> bytes) {
    for (int i = 0; i + 1 < bytes.length; i++) {
      // \n\n
      if (bytes[i] == 10 && bytes[i + 1] == 10) return i;
      // \r\n\r\n
      if (i + 3 < bytes.length && bytes[i] == 13 && bytes[i + 1] == 10 && bytes[i + 2] == 13 && bytes[i + 3] == 10) {
        return i;
      }
    }
    return -1;
  }

  void _parseChunk(Uint8List chunk) {
    final text = utf8.decode(chunk, allowMalformed: true);
    var eventType = 'message';
    String? eventId;
    var dataString = '{}';

    for (final rawLine in text.split(RegExp(r'\r?\n'))) {
      final line = rawLine.trimRight();
      if (line.startsWith('event:')) {
        eventType = line.substring('event:'.length).trim();
      } else if (line.startsWith('id:')) {
        eventId = line.substring('id:'.length).trim();
      } else if (line.startsWith('data:')) {
        dataString = line.substring('data:'.length).trim();
      }
    }

    onEvent(SSEEvent(
      type: eventType,
      id: eventId,
      data: Uint8List.fromList(utf8.encode(dataString)),
    ));
  }
}
