import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../../../core/auth/token_manager.dart';
import '../services/user_service.dart';

/// 订阅计划页面 - 像素级对齐 iOS SubscriptionPlansViewController
class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  final UserService _userService = UserService();
  final PageController _pageController = PageController(viewportFraction: 0.75);
  
  bool _isLoading = true;
  String _currentPlan = 'Free';
  int _selectedPlanIndex = 0;
  _BillingCycle _selectedCycle = _BillingCycle.monthly;
  
  final List<_PlanData> _plans = [
    _PlanData(
      id: 'essential',
      name: 'Essential',
      monthlyPrice: 19.90,
      yearlyPrice: 207.50,
      currency: 'USD',
    ),
    _PlanData(
      id: 'plus',
      name: 'Plus',
      monthlyPrice: 29.90,
      yearlyPrice: 322.92,
      currency: 'USD',
    ),
    _PlanData(
      id: 'ultimate',
      name: 'Ultimate',
      monthlyPrice: 99.90,
      yearlyPrice: 1078.92,
      currency: 'USD',
    ),
  ];

  List<_FeatureRow> _getFeatures(AppLocalizations l10n) => [
    _FeatureRow(title: l10n.featureDailyTests, values: {'essential': '15', 'plus': '50', 'ultimate': 'unlimited'}),
    _FeatureRow(title: l10n.featurePaperPortfolios, values: {'essential': '5', 'plus': 'unlimited', 'ultimate': 'unlimited'}),
    _FeatureRow(title: l10n.featureAutomation, values: {'essential': '10', 'plus': '25', 'ultimate': '50'}),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final userId = TokenManager.shared.userId;
      if (userId != null) {
        final user = await _userService.fetchUserInfo(userId: userId);
        _currentPlan = user.planDisplayName;
      }
    } catch (e) {
      // Handle error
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF151E3D), // rgb(21, 30, 61)
              Color(0xFF0A091A), // rgb(10, 9, 26)
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    // App Bar
                    SliverAppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      pinned: false,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    // Content
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              l10n.subscriptionHeaderTitle,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            // Billing Toggle
                            _buildBillingToggle(l10n),
                            const SizedBox(height: 18),
                            
                            // Trial Banner
                            _buildTrialBanner(l10n),
                          ],
                        ),
                      ),
                    ),
                    
                    // Plan Cards Carousel
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 220,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _plans.length,
                          onPageChanged: (index) {
                            setState(() => _selectedPlanIndex = index);
                          },
                          itemBuilder: (context, index) {
                            return _buildPlanCard(_plans[index], index == _selectedPlanIndex);
                          },
                        ),
                      ),
                    ),
                    
                    // Subscribe Button & Features
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 32),
                            
                            // Subscribe Button
                            _buildSubscribeButton(l10n),
                            const SizedBox(height: 20),
                            
                            // Features Header
                            Text(
                              l10n.subscriptionFeaturesHeader,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 12),
                            
                            // Feature Comparison Table
                            _buildFeatureTable(l10n),
                            const SizedBox(height: 24),
                            
                            // Cancel Button (only for paid users)
                            if (_currentPlan != 'Free') _buildCancelButton(l10n),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildBillingToggle(AppLocalizations l10n) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          _buildToggleButton(
            l10n.billingMonthly,
            _selectedCycle == _BillingCycle.monthly,
            () => setState(() => _selectedCycle = _BillingCycle.monthly),
          ),
          const SizedBox(width: 24),
          _buildToggleButton(
            l10n.billingAnnually,
            _selectedCycle == _BillingCycle.annual,
            () => setState(() => _selectedCycle = _BillingCycle.annual),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xFF3D8AFF) : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildTrialBanner(AppLocalizations l10n) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF4F2CF6), // rgb(79, 44, 246)
            Color(0xFFF9488D), // rgb(249, 72, 141)
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.access_time,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            '${l10n.trialBannerPrefix} ${_plans[_selectedPlanIndex].name} ${l10n.trialBannerSuffix}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(_PlanData plan, bool isSelected) {
    final price = _selectedCycle == _BillingCycle.monthly
        ? plan.monthlyPrice
        : plan.yearlyPrice;
    final period = _selectedCycle == _BillingCycle.monthly ? 'Month' : 'Year';
    final dailyCost = _selectedCycle == _BillingCycle.monthly
        ? price / 30
        : price / 365;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: isSelected ? 1.2 : 1.2,
          color: isSelected ? Colors.transparent : Colors.white.withValues(alpha: 0.18),
        ),
        gradient: isSelected
            ? const LinearGradient(
                colors: [
                  Color(0xFF5421E6), // rgb(84, 33, 230)
                  Color(0xFFF9488D), // rgb(249, 72, 141)
                ],
              )
            : null,
      ),
      child: Stack(
        children: [
          // Gradient border for selected state
          if (isSelected)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF5421E6),
                      Color(0xFFF9488D),
                    ],
                  ),
                ),
              ),
            ),
          // Inner content with dark background
          Container(
            margin: isSelected ? const EdgeInsets.all(2) : EdgeInsets.zero,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isSelected ? 10 : 12),
              color: isSelected ? const Color(0xFF0A091A) : Colors.transparent,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  plan.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF4CD964),
                  ),
                ),
                const SizedBox(height: 10),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${plan.currency} ${price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : const Color(0xFF4CD964),
                        ),
                      ),
                      TextSpan(
                        text: ' / $period',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : const Color(0xFF4CD964),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Daily cost is only ≈ ${plan.currency} ${dailyCost.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscribeButton(AppLocalizations l10n) {
    final isBasicUser = _currentPlan == 'Free';
    
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF3D8AFF),
            Color(0xFF6C5CE7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3D8AFF).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Subscription - Coming Soon')),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          isBasicUser ? l10n.subscriptionCtaSubscribeNow : l10n.subscriptionCtaChangeSubscription,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTable(AppLocalizations l10n) {
    final features = _getFeatures(l10n);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withValues(alpha: 0.07),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          // Feature titles column (30%)
          Expanded(
            flex: 30,
            child: Column(
              children: features.map((f) => _buildFeatureTitleCell(f.title)).toList(),
            ),
          ),
          // Plan columns
          ..._plans.asMap().entries.map((entry) {
            final index = entry.key;
            final plan = entry.value;
            final isSelected = index == _selectedPlanIndex;
            return Expanded(
              flex: 23,
              child: _buildPlanColumn(plan, isSelected, features),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFeatureTitleCell(String title) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white.withValues(alpha: 0.75),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildPlanColumn(_PlanData plan, bool isSelected, List<_FeatureRow> features) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: isSelected
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF5A2CF0), // rgb(90, 44, 240)
                  Color(0xFFF15494), // rgb(241, 84, 148)
                ],
              )
            : null,
        color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
        border: isSelected
            ? null
            : Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Opacity(
        opacity: isSelected ? 1.0 : 0.45,
        child: Column(
          children: features.map((f) {
            final value = f.values[plan.id] ?? '–';
            return Container(
              height: 56,
              alignment: Alignment.center,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCancelButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: () {
          _showCancelConfirmation(l10n);
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white.withValues(alpha: 0.5),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: Text(
          l10n.subscriptionCancelButton,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showCancelConfirmation(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2E),
        title: Text(
          l10n.subscriptionCancelConfirmTitle,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          l10n.subscriptionCancelConfirmMessage,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.subscriptionCancelConfirmCancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Call cancel subscription API
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Subscription cancelled')),
              );
            },
            child: Text(
              l10n.subscriptionCancelConfirmOk,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

enum _BillingCycle { monthly, annual }

class _PlanData {
  final String id;
  final String name;
  final double monthlyPrice;
  final double yearlyPrice;
  final String currency;

  const _PlanData({
    required this.id,
    required this.name,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.currency,
  });
}

class _FeatureRow {
  final String title;
  final Map<String, String> values;

  const _FeatureRow({required this.title, required this.values});
}
