import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../../core/auth/token_manager.dart';
import '../../auth/ui/login_landing_page.dart';
import '../models/user.dart';
import '../services/user_service.dart';
import 'account_page.dart';
import 'change_password_page.dart';
import 'contact_us_page.dart';
import 'language_settings_page.dart';
import 'referral_page.dart';
import 'settings_row.dart';
import 'subscription_page.dart';

/// 「我的」页面 - 对齐 iOS MyViewController
class MyPage extends StatefulWidget {
  const MyPage({super.key});

  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  final UserService _userService = UserService();
  User? _user;
  bool _isLoading = true;
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // 获取用户信息
      final userId = TokenManager.shared.userId;
      final user = await _userService.fetchUserInfo(userId: userId);
      
      // 获取应用版本
      final packageInfo = await PackageInfo.fromPlatform();
      
      if (mounted) {
        setState(() {
          _user = user;
          _appVersion = 'v${packageInfo.version} (${packageInfo.buildNumber})';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleLogout() async {
    final l10n = AppLocalizations.of(context)!;
    
    // 显示确认对话框
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2E),
        title: Text(
          l10n.myLogout,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          l10n.myLogoutConfirm,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.commonConfirm,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _userService.logout();
      if (mounted) {
        // 跳转到登录页面
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginLandingPage()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 背景图
          Positioned.fill(
            child: Image.asset(
              'assets/images/my_page_bg.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.black),
            ),
          ),
          // 内容
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomScrollView(
                    slivers: [
                      // Header 卡片
                      SliverToBoxAdapter(
                        child: _buildHeaderCard(),
                      ),
                      // Section 1: 设置
                      SliverToBoxAdapter(
                        child: _buildSection([
                          SettingsRowData(
                            icon: Icons.card_membership,
                            title: l10n.mySubscriptionPlan,
                            value: _user?.planDisplayName ?? 'Free',
                            showsArrow: true,
                            onTap: () => _navigateToSubscription(),
                          ),
                          SettingsRowData(
                            icon: Icons.language,
                            title: l10n.myLanguage,
                            value: _getLanguageDisplayName(),
                            showsArrow: true,
                            onTap: () => _navigateToLanguageSettings(),
                          ),
                          SettingsRowData(
                            icon: Icons.palette,
                            title: l10n.myTheme,
                            value: l10n.myThemeAutomatic,
                            showsArrow: false,
                            onTap: null,
                          ),
                        ]),
                      ),
                      // Section 2: 账户
                      SliverToBoxAdapter(
                        child: _buildSection([
                          SettingsRowData(
                            icon: Icons.account_circle,
                            title: l10n.myAccount,
                            showsArrow: true,
                            onTap: () => _navigateToAccount(),
                          ),
                          SettingsRowData(
                            icon: Icons.lock,
                            title: l10n.myManagePassword,
                            showsArrow: true,
                            onTap: () => _navigateToChangePassword(),
                          ),
                          SettingsRowData(
                            icon: Icons.card_giftcard,
                            title: l10n.myReferral,
                            showsArrow: true,
                            onTap: () => _navigateToReferral(),
                          ),
                        ]),
                      ),
                      // Section 3: 帮助
                      SliverToBoxAdapter(
                        child: _buildSection([
                          SettingsRowData(
                            icon: Icons.mail,
                            title: l10n.myContactUs,
                            showsArrow: true,
                            onTap: () => _navigateToContactUs(),
                          ),
                          SettingsRowData(
                            icon: Icons.help,
                            title: l10n.myHelpCenter,
                            showsArrow: true,
                            onTap: () => _navigateToHelpCenter(),
                          ),
                        ]),
                      ),
                      // Footer: 登出按钮 + 版本号
                      SliverToBoxAdapter(
                        child: _buildFooter(l10n),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          image: const DecorationImage(
            image: AssetImage('assets/images/avatar_bg.png'),
            fit: BoxFit.cover,
            onError: null,
          ),
          color: const Color(0xFF2C2C2E),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 头像
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/avatar.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFF3A3A3C),
                      child: const Icon(Icons.person, color: Colors.white54, size: 40),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // 名称和邮箱
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _user?.displayName ?? '',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _user?.email ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(List<SettingsRowData> rows) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E).withValues(alpha: 0.8),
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
                SettingsRow(
                  data: row,
                  isFirst: isFirst,
                  isLast: isLast,
                ),
                if (!isLast)
                  Padding(
                    padding: const EdgeInsets.only(left: 52),
                    child: Divider(
                      height: 1,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildFooter(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        children: [
          // 登出按钮
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: _handleLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                l10n.myLogout,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // 版本号
          Text(
            _appVersion,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _getLanguageDisplayName() {
    final locale = Localizations.localeOf(context);
    switch (locale.languageCode) {
      case 'zh':
        if (locale.scriptCode == 'Hant' || locale.countryCode == 'HK' || locale.countryCode == 'TW') {
          return '繁體中文';
        }
        return '简体中文';
      case 'en':
      default:
        return 'English';
    }
  }

  // Navigation methods
  void _navigateToSubscription() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SubscriptionPage()),
    );
  }

  void _navigateToLanguageSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LanguageSettingsPage()),
    );
  }

  void _navigateToAccount() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AccountPage()),
    );
  }

  void _navigateToChangePassword() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
    );
  }

  void _navigateToReferral() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ReferralPage()),
    );
  }

  void _navigateToContactUs() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ContactUsPage()),
    );
  }

  void _navigateToHelpCenter() {
    // Open help center URL or show coming soon
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Help Center - Coming Soon'),
        duration: Duration(seconds: 1),
      ),
    );
  }
}
