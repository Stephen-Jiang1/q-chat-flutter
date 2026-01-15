import 'package:flutter_test/flutter_test.dart';

import 'package:q_chat_flutter/features/auth/models/email_auth_response.dart';

void main() {
  test('EmailAuthResponse.fromJson parses iOS-aligned fields', () {
    final json = <String, Object?>{
      'success': true,
      'message': 'ok',
      'exists': true,
      'user': <String, Object?>{
        '_id': 'u1',
        'username': 'bob',
        'email': 'bob@example.com',
      },
    };

    final resp = EmailAuthResponse.fromJson(json);
    expect(resp.success, true);
    expect(resp.message, 'ok');
    expect(resp.exists, true);
    expect(resp.isRegistered, true);
    expect(resp.user?.id, 'u1');
    expect(resp.user?.username, 'bob');
    expect(resp.user?.email, 'bob@example.com');
  });
}
