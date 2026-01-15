// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:q_chat_flutter/features/auth/ui/login_landing_page.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

void main() {
  testWidgets('Login landing page shows core UI', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: [
          Locale('en'),
          Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
          Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'HK'),
        ],
        home: LoginLandingPage(),
      ),
    );

    expect(find.text('登录或注册账号'), findsOneWidget);
    expect(find.text('解锁专业交易'), findsOneWidget);
    expect(find.text('我的邮箱'), findsOneWidget);
    expect(find.text('登录或注册'), findsOneWidget);
  });
}
