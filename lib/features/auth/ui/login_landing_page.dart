import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/networking/api_exception.dart';
import '../auth_service.dart';
import '../login_credential_store.dart';
import '../models/email_auth_response.dart';
import '../models/login_request.dart';
import '../registration/verification_code_countdown_manager.dart';
import '../registration/verification_countdown_key.dart';
import 'widgets/auth_ui.dart';
import 'verify_email_page.dart';
import 'forgot_password/forgot_password_page.dart';
import '../../main_tab_page.dart';

enum _AuthMode {
  emailOnly,
  passwordRequired,
}

class LoginLandingPage extends StatefulWidget {
  const LoginLandingPage({
    super.key,
    this.authService,
  });

  final AuthService? authService;

  @override
  State<LoginLandingPage> createState() => _LoginLandingPageState();
}

class _LoginLandingPageState extends State<LoginLandingPage> {
  late final AuthService _authService;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  _AuthMode _mode = _AuthMode.emailOnly;
  bool _isLoading = false;
  bool _agreementChecked = true;
  String? _errorText;

  // 记住密码和自动登录
  bool _rememberPassword = false;
  bool _autoLogin = false;
  bool _hasAttemptedAutoLogin = false;

  // SharedPreferences keys
  static const _keyRememberPasswordEnabled = 'login.remember_password_enabled';
  static const _keyAutoLoginEnabled = 'login.auto_login_enabled';
  static const _keyAgreementAccepted = 'login.agreement_accepted';
  static const _keySuppressAutoLogin = 'login.suppress_auto_login';

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _restorePersistedLoginState();
  }

  /// 恢复保存的登录状态 - 对齐iOS
  Future<void> _restorePersistedLoginState() async {
    final prefs = await SharedPreferences.getInstance();

    // 恢复记住密码和自动登录选项状态
    _rememberPassword = prefs.getBool(_keyRememberPasswordEnabled) ?? false;
    _autoLogin = prefs.getBool(_keyAutoLoginEnabled) ?? false;
    _agreementChecked = prefs.getBool(_keyAgreementAccepted) ?? false;

    // 如果记住密码，加载凭证
    if (_rememberPassword) {
      final credential = await LoginCredentialStore.shared.load();
      if (credential != null && 
          credential.email.isNotEmpty && 
          credential.password.isNotEmpty) {
        _emailController.text = credential.email;
        _passwordController.text = credential.password;
        
        if (mounted) {
          setState(() {
            _mode = _AuthMode.passwordRequired;
          });
        }

        // 在界面出现后尝试自动登录
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _attemptAutoLoginIfNeeded(prefs);
        });
        return;
      }
    }

    // 默认聚焦邮箱输入框
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _emailFocus.requestFocus();
    });
  }

  /// 尝试自动登录 - 对齐iOS
  Future<void> _attemptAutoLoginIfNeeded(SharedPreferences prefs) async {
    if (_hasAttemptedAutoLogin) return;
    if (!_rememberPassword) return;
    if (!_autoLogin) return;
    if (!_agreementChecked) return;
    
    final suppressAutoLogin = prefs.getBool(_keySuppressAutoLogin) ?? false;
    if (suppressAutoLogin) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) return;

    _hasAttemptedAutoLogin = true;
    
    // 执行自动登录
    await _performLogin(email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) => email.contains('@') && email.contains('.');

  String _formatError(Object e) {
    if (e is ApiException) return e.message;
    final msg = e.toString();
    if (msg.length > 220) return '${msg.substring(0, 220)}...';
    return msg;
  }

  Future<void> _handlePrimaryCta() async {
    if (_isLoading) return;

    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _errorText = null;
    });

    if (!_agreementChecked) {
      await _presentAgreementConfirmation();
      return;
    }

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

  Future<void> _presentAgreementConfirmation() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          content: Text(l10n.authAgreementNeedConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.commonAgree),
            ),
          ],
        );
      },
    );

    if (ok == true) {
      setState(() {
        _agreementChecked = true;
      });
      await _handlePrimaryCta();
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
        _errorText = _formatError(e);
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
        _errorText = _formatError(e);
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

      // 登录成功后保存凭证 - 对齐iOS
      await _persistCredentialAfterSuccessfulLogin(email, password);
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorText = null;
      });

      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainTabPage()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = _formatError(e);
        _isLoading = false;
      });
    }
  }

  /// 登录成功后保存凭证 - 对齐iOS
  Future<void> _persistCredentialAfterSuccessfulLogin(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 清除自动登录抑制标志
    await prefs.setBool(_keySuppressAutoLogin, false);

    // 只在密码模式下保存凭证
    if (_mode == _AuthMode.passwordRequired) {
      if (_rememberPassword && email.isNotEmpty && password.isNotEmpty) {
        // 保存凭证到安全存储
        await LoginCredentialStore.shared.save(email: email, password: password);
        await prefs.setBool(_keyRememberPasswordEnabled, true);
        await prefs.setBool(_keyAutoLoginEnabled, _autoLogin);
      } else {
        // 清除凭证
        await LoginCredentialStore.shared.clear();
        await prefs.setBool(_keyRememberPasswordEnabled, false);
        await prefs.setBool(_keyAutoLoginEnabled, false);
      }
    }
  }

  void _backToRegister() async {
    // 设置抑制自动登录标志 - 对齐iOS
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySuppressAutoLogin, true);

    setState(() {
      _mode = _AuthMode.emailOnly;
      _passwordController.text = '';
      _errorText = null;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _emailFocus.requestFocus();
    });
  }

  void _openUrlStub(String url) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.authOpenLinkStub(url))),
    );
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

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ForgotPasswordPage(email: email, authService: _authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showPassword = _mode == _AuthMode.passwordRequired;
    final primaryTitle = showPassword ? l10n.authLogin : l10n.authLoginOrSignUp;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuthBackground(showImage: true, gridOverlayAlpha: 0.15),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Center(
                      child: _LoginCard(
                        isLoading: _isLoading,
                        title: l10n.authCardTitle,
                        subtitle: l10n.authCardSubtitle,
                        showPassword: showPassword,
                        primaryTitle: primaryTitle,
                        errorText: _errorText,
                        emailController: _emailController,
                        passwordController: _passwordController,
                        emailFocus: _emailFocus,
                        passwordFocus: _passwordFocus,
                        agreementChecked: _agreementChecked,
                        rememberPassword: _rememberPassword,
                        autoLogin: _autoLogin,
                        onAgreementChanged: (v) {
                          setState(() {
                            _agreementChecked = v;
                          });
                        },
                        onRememberPasswordChanged: (v) {
                          setState(() {
                            _rememberPassword = v;
                            if (!v) _autoLogin = false;
                          });
                        },
                        onAutoLoginChanged: (v) {
                          setState(() {
                            _autoLogin = v;
                          });
                        },
                        onPrimaryPressed: _handlePrimaryCta,
                        onForgotPassword: showPassword ? _openForgotPassword : null,
                        onBackToRegister: showPassword ? _backToRegister : null,
                        onTapUserAgreement: () => _openUrlStub('https://www.quantphemes.com/terms'),
                        onTapPrivacy: () => _openUrlStub('https://www.quantphemes.com/privacy'),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.isLoading,
    required this.title,
    required this.subtitle,
    required this.showPassword,
    required this.primaryTitle,
    required this.errorText,
    required this.emailController,
    required this.passwordController,
    required this.emailFocus,
    required this.passwordFocus,
    required this.agreementChecked,
    required this.rememberPassword,
    required this.autoLogin,
    required this.onAgreementChanged,
    required this.onRememberPasswordChanged,
    required this.onAutoLoginChanged,
    required this.onPrimaryPressed,
    required this.onForgotPassword,
    required this.onBackToRegister,
    required this.onTapUserAgreement,
    required this.onTapPrivacy,
  });

  final bool isLoading;
  final String title;
  final String subtitle;
  final bool showPassword;
  final String primaryTitle;
  final String? errorText;
  final bool rememberPassword;
  final bool autoLogin;

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;

  final bool agreementChecked;
  final ValueChanged<bool> onAgreementChanged;
  final ValueChanged<bool> onRememberPasswordChanged;
  final ValueChanged<bool> onAutoLoginChanged;

  final VoidCallback onPrimaryPressed;
  final VoidCallback? onForgotPassword;
  final VoidCallback? onBackToRegister;

  final VoidCallback onTapUserAgreement;
  final VoidCallback onTapPrivacy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget buildInput({
      required TextEditingController controller,
      required FocusNode focusNode,
      required String hintText,
      required bool enabled,
      required bool obscureText,
      TextInputType? keyboardType,
      TextInputAction? textInputAction,
      VoidCallback? onSubmitted,
    }) {
      return AuthInputPill(
        height: 48,
        radius: 16,
        backgroundAlpha: 0.06,
        borderAlpha: 0.18,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onSubmitted: (_) => onSubmitted?.call(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
              cursorColor: Colors.white,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                isCollapsed: true,
                hintText: hintText,
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 17,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 520),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(20, 20, 20, 0.90),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.30),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.70),
                ),
              ),
              const SizedBox(height: 18),
              const _SocialRow(),
              const SizedBox(height: 16),
              _OrDivider(color: Colors.white.withValues(alpha: 0.30)),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.authEmailLabel,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14),
                ),
              ),
              const SizedBox(height: 8),
              buildInput(
                controller: emailController,
                focusNode: emailFocus,
                hintText: l10n.authEmailHint,
                enabled: !isLoading,
                obscureText: false,
                keyboardType: TextInputType.emailAddress,
                textInputAction: showPassword ? TextInputAction.next : TextInputAction.done,
                onSubmitted: showPassword ? () => passwordFocus.requestFocus() : onPrimaryPressed,
              ),
              if (showPassword) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.authPasswordLabel,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14),
                  ),
                ),
                const SizedBox(height: 8),
                buildInput(
                  controller: passwordController,
                  focusNode: passwordFocus,
                  hintText: l10n.authPasswordHint,
                  enabled: !isLoading,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: onPrimaryPressed,
                ),
                const SizedBox(height: 12),
                // 记住密码和自动登录选项行
                Row(
                  children: [
                    // 记住密码
                    Expanded(
                      child: _buildCheckboxOption(
                        value: rememberPassword,
                        label: l10n.authRememberPassword,
                        onChanged: isLoading ? null : onRememberPasswordChanged,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 自动登录
                    Expanded(
                      child: Opacity(
                        opacity: rememberPassword ? 1.0 : 0.4,
                        child: _buildCheckboxOption(
                          value: autoLogin,
                          label: l10n.authAutoLogin,
                          onChanged: rememberPassword && !isLoading ? onAutoLoginChanged : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: isLoading ? null : onForgotPassword,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 20),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      l10n.authForgotPassword,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.70),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ],
              if (errorText != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    errorText!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              AuthPrimaryButton(title: primaryTitle, enabled: !isLoading, onPressed: onPrimaryPressed),
              if (onBackToRegister != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isLoading ? null : onBackToRegister,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                    ),
                    child: Text(
                      l10n.authBackToSignUp,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _AgreementRow(
                checked: agreementChecked,
                onChanged: onAgreementChanged,
                onTapUserAgreement: onTapUserAgreement,
                onTapPrivacy: onTapPrivacy,
              ),
            ],
          ),
        ),
        if (isLoading)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }

  /// 构建复选框选项
  static Widget _buildCheckboxOption({
    required bool value,
    required String label,
    required ValueChanged<bool>? onChanged,
  }) {
    return GestureDetector(
      onTap: onChanged != null ? () => onChanged(!value) : null,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: value,
              onChanged: onChanged != null ? (v) => onChanged(v ?? false) : null,
              activeColor: const Color(0xFF007AFF),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _SocialItem(label: l10n.authWeChat, assetPath: 'assets/icons/wechat_icon.svg'),
        _SocialItem(label: l10n.authGoogle, assetPath: 'assets/icons/google_icon.svg'),
        _SocialItem(label: l10n.authFacebook, assetPath: 'assets/icons/facebook_icon.svg'),
        _SocialItem(label: l10n.authApple, assetPath: 'assets/icons/apple_icon.png'),
      ],
    );
  }
}

class _SocialItem extends StatelessWidget {
  const _SocialItem({
    required this.label,
    required this.assetPath,
  });

  final String label;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    Widget icon;
    if (assetPath.endsWith('.svg')) {
      icon = SvgPicture.asset(assetPath, width: 34, height: 34);
    } else {
      icon = Image.asset(assetPath, width: 34, height: 34);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkResponse(
          onTap: () {},
          radius: 34,
          child: SizedBox(
            width: 54,
            height: 54,
            child: Center(child: icon),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14),
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: color)),
        const SizedBox(width: 10),
        Text(l10n.authOr, style: TextStyle(color: Colors.white.withValues(alpha: 0.70))),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: color)),
      ],
    );
  }
}

class _AgreementRow extends StatelessWidget {
  const _AgreementRow({
    required this.checked,
    required this.onChanged,
    required this.onTapUserAgreement,
    required this.onTapPrivacy,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTapUserAgreement;
  final VoidCallback onTapPrivacy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final linkStyle = const TextStyle(
      color: Color(0xFF6699FF),
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );

    final normalStyle = TextStyle(color: Colors.white.withValues(alpha: 0.70), fontSize: 11);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Checkbox(
          value: checked,
          onChanged: (v) => onChanged(v ?? false),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.65)),
          checkColor: Colors.black,
          activeColor: Colors.white,
        ),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: normalStyle,
              children: [
                TextSpan(text: l10n.authAgreementPrefix),
                TextSpan(
                  text: l10n.authUserAgreement,
                  style: linkStyle,
                  recognizer: TapGestureRecognizer()..onTap = onTapUserAgreement,
                ),
                TextSpan(text: l10n.authAgreementAnd),
                TextSpan(
                  text: l10n.authPrivacyPolicy,
                  style: linkStyle,
                  recognizer: TapGestureRecognizer()..onTap = onTapPrivacy,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
