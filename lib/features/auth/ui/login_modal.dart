import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../auth_service.dart';
import '../models/email_auth_response.dart';
import '../models/login_request.dart';
import '../registration/verification_code_countdown_manager.dart';
import '../registration/verification_countdown_key.dart';
import 'forgot_password/forgot_password_page.dart';
import 'verify_email_page.dart';

enum _AuthMode {
  emailOnly,
  passwordRequired,
}

class LoginModal extends StatefulWidget {
  const LoginModal({
    super.key,
    this.authService,
  });

  final AuthService? authService;

  @override
  State<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<LoginModal> {
  late final AuthService _authService;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  _AuthMode _mode = _AuthMode.emailOnly;
  bool _isLoading = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _emailFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String get _primaryCtaTitle {
    final l10n = AppLocalizations.of(context)!;
    switch (_mode) {
      case _AuthMode.emailOnly:
        return l10n.authLoginOrSignUp;
      case _AuthMode.passwordRequired:
        return l10n.authLogin;
    }
  }

  bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.');
  }

  Future<void> _handlePrimaryCta() async {
    if (_isLoading) return;

    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _errorText = null;
    });

    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() {
        _errorText = l10n.authInvalidEmail;
      });
      return;
    }

    switch (_mode) {
      case _AuthMode.emailOnly:
        await _checkEmailAndContinue(email);
      case _AuthMode.passwordRequired:
        await _performLogin(email);
    }
  }

  Future<void> _checkEmailAndContinue(String email) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final EmailAuthResponse result = await _authService.emailAuth(email: email);
      if (!mounted) return;

      if (result.success == false) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _errorText = result.message ?? l10n.authServerError;
          _isLoading = false;
        });
        return;
      }

      if (result.isRegistered) {
        setState(() {
          _mode = _AuthMode.passwordRequired;
          _isLoading = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _passwordFocus.requestFocus();
        });
        return;
      }

      setState(() {
        _isLoading = false;
      });
      await _startRegistration(email);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _startRegistration(String email) async {
    final countdownId = VerificationCountdownKey.registerEmail(email);
    final remaining = VerificationCodeCountdownManager.shared.remainingSeconds(countdownId);

    if (remaining > 0) {
      final lockedEmail = VerificationCountdownKey.registerEmailLastEmail();
      if (lockedEmail != null && lockedEmail != VerificationCountdownKey.normalizedEmail(email)) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _errorText = l10n.authTooManyRequests;
        });
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerifyEmailPage(
            email: email,
            codeAlreadySent: true,
            authService: _authService,
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      final ok = await _authService.sendCode(email: email);
      if (!mounted) return;

      if (!ok) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _errorText = l10n.authSendCodeFailed;
          _isLoading = false;
        });
        return;
      }

      VerificationCountdownKey.setRegisterEmailLastEmail(email);
      VerificationCodeCountdownManager.shared.start(identifier: countdownId, durationSeconds: 60);

      setState(() {
        _isLoading = false;
      });

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerifyEmailPage(
            email: email,
            codeAlreadySent: true,
            authService: _authService,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _performLogin(String email) async {
    final l10n = AppLocalizations.of(context)!;
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() {
        _errorText = l10n.authPasswordEmpty;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.login(LoginRequest(email: email, password: password));
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString();
        _isLoading = false;
      });
    }
  }

  void _backToSignUp() {
    setState(() {
      _mode = _AuthMode.emailOnly;
      _passwordController.text = '';
      _errorText = null;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _emailFocus.requestFocus();
    });
  }

  Future<void> _openForgotPassword() async {
    if (_isLoading) return;
    final l10n = AppLocalizations.of(context)!;

    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() {
        _errorText = l10n.authInvalidEmail;
      });
      return;
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    Navigator.of(context).pop(false);

    await navigator.push(
      MaterialPageRoute(
        builder: (_) => ForgotPasswordPage(email: email, authService: _authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showPassword = _mode == _AuthMode.passwordRequired;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                    tooltip: AppLocalizations.of(context)!.commonCancel,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context)!.authCardTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  AppLocalizations.of(context)!.authCardSubtitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context)!.authEmailLabel),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  focusNode: _emailFocus,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  enabled: !_isLoading,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.authEmailHint,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _handlePrimaryCta(),
                ),
                if (showPassword) ...[
                  const SizedBox(height: 14),
                  Text(AppLocalizations.of(context)!.authPasswordLabel),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _passwordController,
                    focusNode: _passwordFocus,
                    obscureText: true,
                    autofillHints: const [AutofillHints.password],
                    enabled: !_isLoading,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)!.authPasswordHint,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _handlePrimaryCta(),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isLoading ? null : _openForgotPassword,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: Colors.white.withValues(alpha: 0.7),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.authForgotPassword,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
                ],
                if (_errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _errorText!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handlePrimaryCta,
                    child: Text(_primaryCtaTitle),
                  ),
                ),
                if (showPassword) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _backToSignUp,
                      child: Text(AppLocalizations.of(context)!.authBackToSignUp),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_isLoading)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.08),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
