import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import 'home/ui/home_page.dart';
import 'my/ui/my_page.dart';

/// 主Tab页面 - 对齐iOS端的底部导航栏
class MainTabPage extends StatefulWidget {
  const MainTabPage({super.key});

  @override
  State<MainTabPage> createState() => _MainTabPageState();
}

class _MainTabPageState extends State<MainTabPage> {
  int _currentIndex = 0;

  // Tab页面列表
  final List<Widget> _pages = [
    const HomePage(),           // AI助手
    const _PlaceholderPage(title: '持仓'), // TODO: 实现持仓页面
    const _PlaceholderPage(title: '跟单'), // TODO: 实现跟单页面
    const MyPage(),             // 我的
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1C1C1E),
        selectedItemColor: const Color(0xFF007AFF),
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat_bubble_outline),
            activeIcon: const Icon(Icons.chat_bubble),
            label: l10n?.tabAIAssistant ?? 'AI助手',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            activeIcon: const Icon(Icons.account_balance_wallet),
            label: l10n?.tabPortfolio ?? '持仓',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.copy_all_outlined),
            activeIcon: const Icon(Icons.copy_all),
            label: l10n?.tabOrders ?? '跟单',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n?.tabProfile ?? '我的',
          ),
        ],
      ),
    );
  }
}

/// 占位页面 - 待实现的Tab页面
class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF1C1C1E),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFF1C1C1E),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 80,
              color: Colors.grey.shade700,
            ),
            const SizedBox(height: 24),
            Text(
              '$title页面',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '敬请期待',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
