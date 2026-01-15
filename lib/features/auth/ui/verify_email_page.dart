import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../../core/networking/api_exception.dart';
import '../auth_service.dart';
import '../registration/verification_code_countdown_manager.dart';
import '../registration/verification_countdown_key.dart';
import 'register/create_password_page.dart';
import 'widgets/auth_ui.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({
    super.key,
    required this.email,
    required this.codeAlreadySent,
    this.authService,
  });

  final String email;
  final bool codeAlreadySent;
  final AuthService? authService;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  late final AuthService _authService;

  final _codeController = TextEditingController();
  final _codeFocus = FocusNode();

  bool _isLoading = false;
  String? _errorText;

  late final String _countdownId;
  int? _listenerId;
  int _remaining = 0;

  String _formatError(Object e) {
    if (e is ApiException) return e.message;
    final msg = e.toString();
    if (msg.length > 220) return '${msg.substring(0, 220)}...';
    return msg;
  }

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();

    _countdownId = VerificationCountdownKey.registerEmail(widget.email);
    _remaining = VerificationCodeCountdownManager.shared.remainingSeconds(_countdownId);

    _listenerId = VerificationCodeCountdownManager.shared.addListener((id, remaining) {
      if (id != _countdownId || !mounted) return;
      if (remaining == _remaining) return;
      setState(() {
        _remaining = remaining;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _codeFocus.requestFocus();
    });

    if (!widget.codeAlreadySent && _remaining == 0) {
      _sendCode(showLoading: false);
    }
  }

  @override
  void dispose() {
    if (_listenerId != null) {
      VerificationCodeCountdownManager.shared.removeListener(_listenerId!);
    }
    _codeController.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  Future<void> _sendCode({required bool showLoading}) async {
    if (_isLoading) return;
    setState(() {
      _errorText = null;
    });

    if (VerificationCodeCountdownManager.shared.remainingSeconds(_countdownId) > 0) {
      return;
    }

    if (showLoading) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final ok = await _authService.sendCode(email: widget.email);
      if (!mounted) return;

      if (!ok) {
        setState(() {
          _errorText = AppLocalizations.of(context)!.authSendCodeFailed;
        });
        return;
      }

      VerificationCountdownKey.setRegisterEmailLastEmail(widget.email);
      VerificationCodeCountdownManager.shared.start(identifier: _countdownId, durationSeconds: 60);
      setState(() {
        _remaining = VerificationCodeCountdownManager.shared.remainingSeconds(_countdownId);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = _formatError(e);
      });
    } finally {
      if (mounted && showLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _verifyCode() async {
    if (_isLoading) return;

    final raw = _codeController.text;
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final code = digits.length > 6 ? digits.substring(0, 6) : digits;
    if (code.length != 6) {
      setState(() {
        _errorText = AppLocalizations.of(context)!.verifyEmailNeed6Digits;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      await _authService.verifyCode(email: widget.email, code: code);
      if (!mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CreatePasswordPage(
            email: widget.email,
            authService: _authService,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = _formatError(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showDidNotReceiveHint() {
    showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          content: Text(l10n.verifyEmailDidNotReceiveHint),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rawInput = _codeController.text.replaceAll(RegExp(r'\D'), '');
    final canSubmit = rawInput.length == 6;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuthBackground(showImage: true, gridOverlayAlpha: 0.15),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AuthBackButton(
                      enabled: !_isLoading,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.verifyEmailTitle,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.verifyEmailSubtitle(widget.email),
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.7),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    l10n.verifyEmailCodeLabel,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _CodeInputPill(
                    controller: _codeController,
                    focusNode: _codeFocus,
                    enabled: !_isLoading,
                    remainingSeconds: _remaining,
                    onTapSendCode: () => _sendCode(showLoading: true),
                    onChanged: (val) => setState(() {}),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorText!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 90),
                    child: AuthPrimaryButton(
                      title: l10n.verifyEmailNext,
                      enabled: !_isLoading && canSubmit,
                      onPressed: _verifyCode,
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: _isLoading ? null : _showDidNotReceiveHint,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white.withValues(alpha: 0.7),
                      ),
                      child: Text(
                        l10n.verifyEmailDidNotReceive,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.3),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}

class _CodeInputPill extends StatelessWidget {
  const _CodeInputPill({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.remainingSeconds,
    required this.onTapSendCode,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final int remainingSeconds;
  final VoidCallback onTapSendCode;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSend = remainingSeconds <= 0 && enabled;
    final actionText = remainingSeconds > 0
        ? l10n.verifyEmailCodeSentSeconds(remainingSeconds)
        : l10n.verifyEmailGetCode;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1),
      ),
      padding: const EdgeInsets.only(left: 16, right: 8),
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              cursorColor: Colors.white,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (raw) {
                final digits = raw.replaceAll(RegExp(r'\D'), '');
                final clipped = digits.length > 6 ? digits.substring(0, 6) : digits;
                if (clipped != raw) {
                  controller.text = clipped;
                  controller.selection = TextSelection.fromPosition(TextPosition(offset: clipped.length));
                }
                onChanged?.call(clipped);
              },
            ),
          ),
          TextButton(
            onPressed: canSend ? onTapSendCode : null,
            child: Text(
              actionText,
              style: TextStyle(
                color: Colors.white.withValues(alpha: canSend ? 1.0 : 0.5),
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
