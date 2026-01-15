import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../../../core/networking/api_exception.dart';
import '../../auth_service.dart';
import '../widgets/auth_ui.dart';

/// iOS parity: `ResetPasswordViewController`
/// - Enter reset token + new password
/// - POST `/account/update-password` with body `{ resetToken, password }`
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({
    super.key,
    this.email = '',
    this.prefilledToken = '',
    this.authService,
  });

  final String email;
  final String prefilledToken;
  final AuthService? authService;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late final AuthService _authService;

  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();

  final _codeFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _codeController.text = widget.prefilledToken;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _codeFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    _codeFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _alert(String message) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.commonOk),
            ),
          ],
        );
      },
    );
  }

  String _formatError(Object e) {
    if (e is ApiException) return e.message;
    final msg = e.toString();
    if (msg.length > 220) return '${msg.substring(0, 220)}...';
    return msg;
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    final l10n = AppLocalizations.of(context)!;
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      await _alert(l10n.errorEmptyCode);
      return;
    }

    final password = _passwordController.text;
    if (password.isEmpty) {
      await _alert(l10n.errorEmptyPassword);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.resetPasswordUpdate(token: code, newPassword: password);
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(l10n.commonSuccess),
            content: Text(l10n.resetPasswordSuccess),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.commonOk),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      await _alert(_formatError(e));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _inputField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required bool enabled,
    bool obscureText = false,
    TextInputAction? textInputAction,
    VoidCallback? onSubmitted,
  }) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        obscureText: obscureText,
        textInputAction: textInputAction,
        onSubmitted: (_) => onSubmitted?.call(),
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        cursorColor: Colors.white,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color.fromRGBO(26, 26, 26, 1),
          hintText: hintText,
          hintStyle: const TextStyle(color: Colors.grey),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10), width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.25), width: 1),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuthBackground(showImage: false, gridOverlayAlpha: 0.15),
          SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: 8,
                  left: 20,
                  child: AuthBackButton(
                    enabled: !_isLoading,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: Transform.translate(
                      offset: const Offset(0, -40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.resetPasswordTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 32),
                          _inputField(
                            controller: _codeController,
                            focusNode: _codeFocus,
                            hintText: l10n.resetPasswordCodePlaceholder,
                            enabled: !_isLoading,
                            textInputAction: TextInputAction.next,
                            onSubmitted: () => _passwordFocus.requestFocus(),
                          ),
                          const SizedBox(height: 16),
                          _inputField(
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            hintText: l10n.resetPasswordNewPasswordPlaceholder,
                            enabled: !_isLoading,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            onSubmitted: _submit,
                          ),
                          const SizedBox(height: 24),
                          AuthPrimaryButton(
                            title: l10n.commonSubmit,
                            enabled: !_isLoading,
                            onPressed: _submit,
                            height: 48,
                            radius: 24,
                            fontSize: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.15),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}
