import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../auth/auth_service.dart';

/// 修改密码页面 - 对齐 iOS ChangePasswordViewController
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _authService = AuthService();
  
  bool _currentVisible = false;
  bool _newVisible = false;
  bool _confirmVisible = false;
  bool _isLoading = false;
  
  bool _lengthOk = false;
  bool _numberOk = false;
  bool _upperOk = false;
  bool _isValid = false;
  bool _isMismatch = false;

  @override
  void initState() {
    super.initState();
    _currentController.addListener(_validate);
    _newController.addListener(_validate);
    _confirmController.addListener(_validate);
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _validate() {
    final current = _currentController.text;
    final newPass = _newController.text;
    final confirm = _confirmController.text;
    
    final lengthOk = newPass.length >= 8 && newPass.length <= 128;
    final numberOk = newPass.contains(RegExp(r'[0-9]'));
    final upperOk = newPass.contains(RegExp(r'[A-Z]'));
    final mismatch = newPass.isNotEmpty && confirm.isNotEmpty && newPass != confirm;
    final valid = current.isNotEmpty && 
                  newPass == confirm && 
                  lengthOk && 
                  numberOk && 
                  upperOk && 
                  current != newPass;
    
    setState(() {
      _lengthOk = lengthOk;
      _numberOk = numberOk;
      _upperOk = upperOk;
      _isMismatch = mismatch;
      _isValid = valid;
    });
  }

  Future<void> _save() async {
    if (!_isValid || _isLoading) return;
    
    setState(() => _isLoading = true);
    
    try {
      await _authService.changePassword(
        oldPassword: _currentController.text,
        newPassword: _newController.text,
      );
      
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF2C2C2E),
            content: Text(
              l10n.passwordUpdatedSuccess,
              style: const TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: Text(l10n.commonOk),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.passwordChangeTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          TextButton(
            onPressed: _isValid && !_isLoading ? _save : null,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white54,
                    ),
                  )
                : Text(
                    l10n.commonOk,
                    style: TextStyle(
                      color: _isValid ? Colors.blue : Colors.grey,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current password
              _buildLabel(l10n.passwordCurrent),
              const SizedBox(height: 8),
              _buildPasswordField(
                controller: _currentController,
                placeholder: l10n.passwordPlaceholderCurrent,
                isVisible: _currentVisible,
                onToggle: () => setState(() => _currentVisible = !_currentVisible),
              ),
              
              // Forgot password link
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // TODO: Navigate to forgot password
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Forgot password - Coming Soon')),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text(
                    l10n.passwordForgot,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // New password
              _buildLabel(l10n.passwordNew),
              const SizedBox(height: 8),
              _buildPasswordField(
                controller: _newController,
                placeholder: l10n.passwordPlaceholderNew,
                isVisible: _newVisible,
                onToggle: () => setState(() => _newVisible = !_newVisible),
              ),
              
              const SizedBox(height: 20),
              
              // Confirm password
              _buildLabel(l10n.passwordConfirm),
              const SizedBox(height: 8),
              _buildPasswordField(
                controller: _confirmController,
                placeholder: l10n.passwordPlaceholderConfirm,
                isVisible: _confirmVisible,
                onToggle: () => setState(() => _confirmVisible = !_confirmVisible),
                showSuccessIcon: _isValid,
                showError: _isMismatch,
              ),
              
              // Mismatch warning
              if (_isMismatch) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.passwordMismatch,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 13,
                  ),
                ),
              ],
              
              const SizedBox(height: 20),
              
              // Password rules
              _buildRule(l10n.passwordRuleLength, _lengthOk),
              const SizedBox(height: 8),
              _buildRule(l10n.passwordRuleNumber, _numberOk),
              const SizedBox(height: 8),
              _buildRule(l10n.passwordRuleUpper, _upperOk),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String placeholder,
    required bool isVisible,
    required VoidCallback onToggle,
    bool showSuccessIcon = false,
    bool showError = false,
  }) {
    Color borderColor = Colors.transparent;
    if (showError) {
      borderColor = Colors.red;
    } else if (showSuccessIcon) {
      borderColor = Colors.green;
    }
    
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF212121),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: borderColor == Colors.transparent ? 0 : 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: !isVisible,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: TextStyle(color: Colors.grey[600]),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ),
          if (showSuccessIcon)
            const Padding(
              padding: EdgeInsets.only(right: 10),
              child: Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 20,
              ),
            ),
          IconButton(
            icon: Icon(
              isVisible ? Icons.visibility : Icons.visibility_off,
              color: Colors.grey[600],
              size: 20,
            ),
            onPressed: onToggle,
          ),
        ],
      ),
    );
  }

  Widget _buildRule(String text, bool satisfied) {
    return Row(
      children: [
        Icon(
          satisfied ? Icons.check_circle : Icons.circle_outlined,
          size: 18,
          color: satisfied ? Colors.green : Colors.grey[600],
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontSize: 15,
            color: satisfied ? Colors.grey[400] : Colors.white,
          ),
        ),
      ],
    );
  }
}
