import 'package:flutter_test/flutter_test.dart';

import 'package:q_chat_flutter/features/auth/models/login_data.dart';

void main() {
  test('LoginData parses iOS-aligned fields', () {
    final json = {
      '_id': 'u123',
      'username': 'alice',
      'email': 'a@example.com',
      'status': 'ACTIVE',
      'currentPlan': 'PRO',
      'accessToken': 'access',
      'refreshToken': 'refresh',
    };

    final data = LoginData.fromJson(json);

    expect(data.id, 'u123');
    expect(data.username, 'alice');
    expect(data.email, 'a@example.com');
    expect(data.status, 'ACTIVE');
    expect(data.currentPlan, 'PRO');
    expect(data.accessToken, 'access');
    expect(data.refreshToken, 'refresh');
  });
}
