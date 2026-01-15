import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/networking/api.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/networking/api_exception.dart';
import 'sse_event.dart';
import 'sse_stream.dart';

class ChatNewData {
  const ChatNewData({required this.chatId});

  final String chatId;

  static ChatNewData fromJson(Object? json) {
    final map = (json is Map<String, dynamic>) ? json : <String, dynamic>{};
    final id = map['chatId'];
    if (id is String && id.isNotEmpty) return ChatNewData(chatId: id);
    throw NoDataException(message: 'Missing chatId');
  }
}

class ChatMessageResponse {
  const ChatMessageResponse({
    required this.success,
    required this.reply,
    required this.suggestions,
  });

  final bool? success;
  final String? reply;
  final List<String>? suggestions;

  static ChatMessageResponse fromJson(Object? json) {
    final map = (json is Map<String, dynamic>) ? json : <String, dynamic>{};
    return ChatMessageResponse(
      success: map['success'] as bool?,
      reply: map['reply'] as String?,
      suggestions: (map['suggestions'] is List)
          ? (map['suggestions'] as List).whereType<String>().toList()
          : null,
    );
  }
}

class ChatService {
  ChatService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient.shared;

  final ApiClient _apiClient;

  Future<String> createSession({String? title}) async {
    final data = await _apiClient.requestEnvelope<ChatNewData>(
      Api.chatNew(),
      body: {'title': title ?? ''},
      dataDecoder: (json) => ChatNewData.fromJson(json),
    );
    return data.chatId;
  }

  Future<ChatMessageResponse> sendMessage({required String chatId, required String message}) async {
    final resp = await _apiClient.request<ChatMessageResponse>(
      Api.chatMessage(),
      body: {
        'chatId': chatId,
        'message': message,
      },
      decoder: (json) {
        if (json is Map<String, Object?>) {
          return ChatMessageResponse.fromJson(json.cast<String, dynamic>());
        }
        if (json is Map<String, dynamic>) {
          return ChatMessageResponse.fromJson(json);
        }
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
    );
    return resp;
  }

  /// SSE stream aligned with iOS ChatService.streamMessage:
  /// POST /chat/message-stream
  /// body: { chatId, prompt, mode: 1, systemMsg: {} }
  SSEStreamHandle streamMessage({
    required String chatId,
    required String prompt,
    required void Function(SSEEvent event) onEvent,
    SSEStreamOptions options = SSEStreamOptions.defaults,
    http.Client? client,
  }) {
    final url = SSEStream.buildUrl('/chat/message-stream');

    return SSEStream.start(
      url: url,
      requestBuilder: () {
        return SSEStream.buildJsonSseRequest(
          url: url,
          jsonBody: <String, Object?>{
            'chatId': chatId,
            'prompt': prompt,
            'mode': 1,
            'systemMsg': <String, Object?>{},
          },
        );
      },
      onEvent: onEvent,
      options: options,
      client: client,
    );
  }

  static String? parseChunk(Uint8List data) {
    // Mirrors iOS HomeViewController.parseChunk
    try {
      final text = utf8.decode(data, allowMalformed: true);
      final obj = jsonDecode(text);
      if (obj is Map<String, dynamic>) {
        final delta = obj['delta'];
        if (delta is String) return delta;
        final t = obj['text'];
        if (t is String) return t;
        final d = obj['data'];
        if (d is String) return d;
        final msg = obj['message'];
        if (msg is String) return msg;
        if (d is Map<String, dynamic>) {
          final nested = d['message'];
          if (nested is String) return nested;
        }
      }
    } catch (_) {
      // fall through
    }

    final raw = utf8.decode(data, allowMalformed: true).trim();
    if (raw.isEmpty || raw == '{}' || raw == 'null') return null;
    return raw;
  }
}
