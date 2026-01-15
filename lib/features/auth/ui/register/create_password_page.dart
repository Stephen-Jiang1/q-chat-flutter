import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../auth_service.dart';
import 'fill_name_page.dart';
import '../widgets/auth_ui.dart';

class CreatePasswordPage extends StatefulWidget {
  const CreatePasswordPage({
    super.key,
    required this.email,
    this.authService,
  });

  final String email;
  final AuthService? authService;

  @override
  State<CreatePasswordPage> createState() => _CreatePasswordPageState();
}

class _CreatePasswordPageState extends State<CreatePasswordPage> {
  late final AuthService _authService;

  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscure = true;
  final bool _isLoading = false;
  String? _errorText;

  bool _hasNumber(String v) => RegExp(r'[0-9]').hasMatch(v);
  bool _hasUpper(String v) => RegExp(r'[A-Z]').hasMatch(v);

  bool _isValidPassword(String v) {
    final pwd = v.trim();
    final okLen = pwd.length >= 8 && pwd.length <= 128;
    return okLen && _hasNumber(pwd) && _hasUpper(pwd);
  }

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _passwordFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_isLoading) return;
    final l10n = AppLocalizations.of(context)!;
    final pwd = _passwordController.text.trim();

    if (!_isValidPassword(pwd)) {
      setState(() {
        _errorText = l10n.registerPasswordInvalid;
      });
      return;
    }

    setState(() {
      _errorText = null;
    });

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FillNamePage(
          email: widget.email,
          password: pwd,
          authService: _authService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pwd = _passwordController.text.trim();

    final okLen = pwd.length >= 8 && pwd.length <= 128;
    final hasNum = _hasNumber(pwd);
    final hasUpper = _hasUpper(pwd);
    final canSubmit = !_isLoading && okLen && hasNum && hasUpper;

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
                    l10n.registerPasswordTitle,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    l10n.registerPasswordLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color.fromRGBO(255, 255, 255, 0.7),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AuthInputPill(
                    radius: 20,
                    child: _PasswordFieldRow(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      enabled: !_isLoading,
                      hintText: l10n.registerPasswordHint,
                      obscureText: _obscure,
                      onToggleObscure: () {
                        setState(() {
                          _obscure = !_obscure;
                        });
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorText!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _RuleRow(text: l10n.registerPasswordRuleLength, satisfied: okLen),
                  const SizedBox(height: 10),
                  _RuleRow(text: l10n.registerPasswordRuleNumber, satisfied: hasNum),
                  const SizedBox(height: 10),
                  _RuleRow(text: l10n.registerPasswordRuleUpper, satisfied: hasUpper),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 90),
                    child: AuthPrimaryButton(
                      title: l10n.registerPasswordNext,
                      enabled: canSubmit,
                      onPressed: _next,
                    ),
                  ),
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

class _PasswordFieldRow extends StatelessWidget {
  const _PasswordFieldRow({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.hintText,
    required this.obscureText,
    required this.onToggleObscure,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final String hintText;
  final bool obscureText;
  final VoidCallback onToggleObscure;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              obscureText: obscureText,
              autocorrect: false,
              enableSuggestions: false,
              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500),
              cursorColor: Colors.white,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.35)),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: onChanged,
            ),
          ),
          IconButton(
            onPressed: enabled ? onToggleObscure : null,
            icon: Icon(
              obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.text,
    required this.satisfied,
  });

  final String text;
  final bool satisfied;

  @override
  Widget build(BuildContext context) {
    final color = satisfied ? const Color(0xFF25A750) : Colors.white.withValues(alpha: 0.45);
    return Row(
      children: [
        Icon(Icons.check, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
