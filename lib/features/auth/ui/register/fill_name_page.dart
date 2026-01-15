import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../../../core/networking/api_exception.dart';
import '../../auth_service.dart';
import '../../models/login_request.dart';
import 'register_success_page.dart';
import '../widgets/auth_ui.dart';

class FillNamePage extends StatefulWidget {
  const FillNamePage({
    super.key,
    required this.email,
    required this.password,
    this.authService,
  });

  final String email;
  final String password;
  final AuthService? authService;

  @override
  State<FillNamePage> createState() => _FillNamePageState();
}

class _FillNamePageState extends State<FillNamePage> {
  late final AuthService _authService;

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  final _firstFocus = FocusNode();
  final _lastFocus = FocusNode();

  bool _isLoading = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _firstFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _firstFocus.dispose();
    _lastFocus.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    return !_isLoading && first.isNotEmpty && last.isNotEmpty;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;

    final l10n = AppLocalizations.of(context)!;
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      await _authService.register(
        email: widget.email,
        password: widget.password,
        firstName: first,
        lastName: last,
      );

      await _authService.login(LoginRequest(email: widget.email, password: widget.password));

      if (!mounted) return;

      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => RegisterSuccessPage(email: widget.email),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e is ApiException ? e.message : l10n.registerErrorFailed;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
                    l10n.registerNameTitle,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    l10n.registerNameFirst,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color.fromRGBO(255, 255, 255, 0.7),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AuthInputPill(
                    radius: 18,
                    child: _NameField(
                      controller: _firstNameController,
                      focusNode: _firstFocus,
                      enabled: !_isLoading,
                      hintText: l10n.registerNameFirst,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _lastFocus.requestFocus(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.registerNameLast,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color.fromRGBO(255, 255, 255, 0.7),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AuthInputPill(
                    radius: 18,
                    child: _NameField(
                      controller: _lastNameController,
                      focusNode: _lastFocus,
                      enabled: !_isLoading,
                      hintText: l10n.registerNameLast,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _submit(),
                    ),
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
                      title: l10n.registerNameNext,
                      enabled: _canSubmit,
                      onPressed: _submit,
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

class _NameField extends StatelessWidget {
  const _NameField({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.hintText,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final String hintText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          textInputAction: textInputAction,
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
          onSubmitted: onSubmitted,
        ),
      ),
    );
  }
}
