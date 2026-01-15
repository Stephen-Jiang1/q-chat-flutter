import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import 'login_modal.dart';

class LoginEntryPage extends StatefulWidget {
  const LoginEntryPage({
    super.key,
    this.autoPresentLogin = true,
  });

  final bool autoPresentLogin;

  @override
  State<LoginEntryPage> createState() => _LoginEntryPageState();
}

class _LoginEntryPageState extends State<LoginEntryPage> {
  bool _hasShown = false;
  bool _loggedIn = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!widget.autoPresentLogin) return;

    if (_hasShown) return;
    _hasShown = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _openLogin();
    });
  }

  Future<void> _openLogin() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) => const LoginModal(),
    );

    if (!mounted) return;

    setState(() {
      _loggedIn = result == true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loggedIn ? l10n.authLoggedInStatus : l10n.authNotLoggedInStatus),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _openLogin,
              child: Text(l10n.authLoginOrSignUp),
            ),
          ],
        ),
      ),
    );
  }
}
