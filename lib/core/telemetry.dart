import 'package:flutter/foundation.dart';

class Analytics {
  static void track(String event, {Map<String, Object?>? props}) {
    if (!kDebugMode) return;
    final desc = props?.entries.map((e) => '${e.key}=${e.value}').join(', ') ?? '-';
    // ignore: avoid_print
    print('[Analytics] $event: $desc');
  }
}

class ErrorReporter {
  static void capture(Object error, {StackTrace? stackTrace, Map<String, Object?>? context}) {
    if (!kDebugMode) return;
    final ctx = context?.entries.map((e) => '${e.key}=${e.value}').join(', ') ?? '-';
    // ignore: avoid_print
    print('[Error] $error | ctx: $ctx');
    if (stackTrace != null) {
      // ignore: avoid_print
      print(stackTrace);
    }
  }
}
