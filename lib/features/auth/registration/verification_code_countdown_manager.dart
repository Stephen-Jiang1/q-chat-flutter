import 'dart:async';

typedef CountdownListener = void Function(String identifier, int remainingSeconds);

/// A lightweight in-memory cooldown manager.
///
/// Mirrors iOS `VerificationCodeCountdownManager` behavior at a functional level
/// for the register-email verification use case.
class VerificationCodeCountdownManager {
  VerificationCodeCountdownManager._();

  static final VerificationCodeCountdownManager shared = VerificationCodeCountdownManager._();

  final Map<String, DateTime> _endTimes = <String, DateTime>{};
  final Map<int, CountdownListener> _listeners = <int, CountdownListener>{};

  Timer? _timer;
  int _listenerSeq = 0;

  int addListener(CountdownListener listener) {
    final id = ++_listenerSeq;
    _listeners[id] = listener;
    return id;
  }

  void removeListener(int id) {
    _listeners.remove(id);
    if (_listeners.isEmpty && _endTimes.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }

  void start({required String identifier, required int durationSeconds}) {
    _endTimes[identifier] = DateTime.now().add(Duration(seconds: durationSeconds));
    _ensureTimer();
    _tick();
  }

  int remainingSeconds(String identifier) {
    final end = _endTimes[identifier];
    if (end == null) return 0;
    final diff = end.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_endTimes.isEmpty) {
      _timer?.cancel();
      _timer = null;
      return;
    }

    final now = DateTime.now();
    final expired = <String>[];

    for (final entry in _endTimes.entries) {
      final remaining = entry.value.difference(now).inSeconds;
      final clipped = remaining > 0 ? remaining : 0;

      for (final listener in _listeners.values) {
        listener(entry.key, clipped);
      }

      if (clipped == 0) {
        expired.add(entry.key);
      }
    }

    for (final id in expired) {
      _endTimes.remove(id);
    }

    if (_endTimes.isEmpty && _listeners.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }
}
