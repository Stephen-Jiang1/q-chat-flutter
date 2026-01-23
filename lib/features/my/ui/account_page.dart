import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../../core/auth/token_manager.dart';
import '../models/user.dart';
import '../services/user_service.dart';
import 'change_password_page.dart';

/// 账户页面 - 对齐 iOS AccountViewController
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final UserService _userService = UserService();
  User? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    setState(() => _isLoading = true);
    try {
      final userId = TokenManager.shared.userId;
      final user = await _userService.fetchUserInfo(userId: userId);
      if (mounted) {
        setState(() {
          _user = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _maskedEmail(String? email) {
    if (email == null) return '';
    final atIndex = email.indexOf('@');
    if (atIndex <= 0) return email;
    final name = email.substring(0, atIndex);
    final domain = email.substring(atIndex);
    if (name.length <= 2) {
      return '$name****$domain';
    }
    final prefixCount = (name.length / 2).ceil().clamp(2, name.length);
    return '${name.substring(0, prefixCount)}****$domain';
  }

  void _showComingSoon() {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.commonComingSoon),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.myAccount),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  children: [
                    // Section 1: Profile
                    _buildSection([
                      _AccountRowData(
                        title: l10n.accountProfilePicture,
                        showsArrow: true,
                        showsAvatar: true,
                        onTap: _showComingSoon,
                      ),
                      _AccountRowData(
                        title: l10n.accountName,
                        value: _user?.displayName,
                        showsArrow: true,
                        onTap: _showComingSoon,
                      ),
                      _AccountRowData(
                        title: l10n.accountGender,
                        value: null,
                        showsArrow: true,
                        onTap: _showComingSoon,
                      ),
                    ]),
                    const SizedBox(height: 20),
                    
                    // Section 2: Contact
                    _buildSection([
                      _AccountRowData(
                        title: l10n.accountPhone,
                        value: null,
                        showsArrow: true,
                        onTap: _showComingSoon,
                      ),
                      _AccountRowData(
                        title: l10n.accountEmail,
                        value: _maskedEmail(_user?.email),
                        showsArrow: false,
                        onTap: null,
                      ),
                    ]),
                    const SizedBox(height: 20),
                    
                    // Section 3: Password
                    _buildSection([
                      _AccountRowData(
                        title: l10n.passwordChangeTitle,
                        showsArrow: true,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ChangePasswordPage(),
                            ),
                          );
                        },
                      ),
                    ]),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildSection(List<_AccountRowData> rows) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final index = entry.key;
          final row = entry.value;
          final isFirst = index == 0;
          final isLast = index == rows.length - 1;

          return Column(
            children: [
              _AccountRow(
                data: row,
                isFirst: isFirst,
                isLast: isLast,
              ),
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _AccountRowData {
  final String title;
  final String? value;
  final bool showsArrow;
  final bool showsAvatar;
  final VoidCallback? onTap;

  const _AccountRowData({
    required this.title,
    this.value,
    this.showsArrow = true,
    this.showsAvatar = false,
    this.onTap,
  });
}

class _AccountRow extends StatelessWidget {
  final _AccountRowData data;
  final bool isFirst;
  final bool isLast;

  const _AccountRow({
    required this.data,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: data.onTap,
        borderRadius: BorderRadius.vertical(
          top: isFirst ? const Radius.circular(16) : Radius.zero,
          bottom: isLast ? const Radius.circular(16) : Radius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              // Title
              Expanded(
                child: Text(
                  data.title,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
              // Avatar or Value
              if (data.showsAvatar) ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF3A3A3C),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/avatar.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.person,
                        color: Colors.white54,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ] else if (data.value != null) ...[
                Text(
                  data.value!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              // Arrow
              if (data.showsArrow)
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
