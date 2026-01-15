import 'dart:typed_data';

class SSEEvent {
  SSEEvent({
    required this.type,
    required this.data,
    this.id,
  });

  final String type;
  final String? id;
  final Uint8List data;
}
