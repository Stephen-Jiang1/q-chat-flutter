import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../auth_service.dart';
import '../widgets/auth_ui.dart';

/// iOS parity: `ForgotPasswordViewController`
/// - Shows a mailbox message (no email enumeration)
/// - Automatically triggers reset email once when the screen appears
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    super.key,
    required this.email,
    this.authService,
  });

  final String email;
  final AuthService? authService;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final AuthService _authService;

  bool _isLoading = false;
  bool _hasTriggeredResetEmail = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();

    // Mirror iOS viewDidAppear: trigger after first frame so loading is visible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerResetEmailOnce();
    });
  }

  Future<void> _triggerResetEmailOnce() async {
    if (_hasTriggeredResetEmail) return;
    _hasTriggeredResetEmail = true;

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.resetPassword(email: widget.email);
    } catch (_) {
      // Frontend parity: keep message generic to avoid email enumeration.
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

    // iOS parity notes:
    // - iOS uses a transparent navigation bar (back arrow only).
    // - titleLabel top = safeArea.top + 64, where safeArea is BELOW nav bar.
    // - In Flutter, SafeArea.top does NOT include a nav bar height.
    //   Approximate iOS by adding 44 (UINavigationBar height).
    const titleTopFromSafeArea = 64.0 + 44.0;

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
                // Back button (overlay, does not affect layout)
                Positioned(
                  top: 8,
                  left: 20,
                  child: AuthBackButton(
                    enabled: !_isLoading,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),

                // Main content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: titleTopFromSafeArea),
                      Text(
                        l10n.forgotPasswordMailboxTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          l10n.forgotPasswordMailboxDesc,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: AuthPrimaryButton(
                          title: l10n.forgotPasswordBackToLogin,
                          enabled: !_isLoading,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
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
