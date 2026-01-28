import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/token_manager.dart';
import '../../../core/networking/api.dart';
import '../../../core/networking/api_client.dart';
import '../services/user_service.dart';

/// 订阅计划页面 - 完整对齐 iOS 逻辑
/// 包括：网页支付、下拉刷新、订阅状态管理、取消/重新订阅
class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  final UserService _userService = UserService();
  final ApiClient _apiClient = ApiClient.shared;
  final PageController _pageController = PageController(viewportFraction: 0.75);
  
  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isSubmitting = false;
  
  // 订阅状态
  String? _currentPlanType; // future/pro/premium
  String? _currentBillingCycle; // monthly/yearly
  bool _isBasicUser = true;
  Map<String, dynamic>? _pendingChange;
  DateTime? _currentSubscriptionEndDate;
  
  // UI 状态
  int _selectedPlanIndex = 1; // 默认选中 Plus (中间)
  _BillingCycle _selectedCycle = _BillingCycle.monthly;
  
  final List<_PlanData> _plans = [
    _PlanData(id: 'essential', name: 'Essential', monthlyPrice: 19.90, yearlyPrice: 207.50, currency: 'USD'),
    _PlanData(id: 'plus', name: 'Plus', monthlyPrice: 29.90, yearlyPrice: 322.92, currency: 'USD'),
    _PlanData(id: 'ultimate', name: 'Ultimate', monthlyPrice: 99.90, yearlyPrice: 1078.92, currency: 'USD'),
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
      await _fetchPlanInfos(userId);
      await _fetchCurrentSubscription(userId);
    } catch (e) {
      if (mounted) {
        _showError('加载失败: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchPlanInfos(String? userId) async {
    try {
      final endpoint = Api.planInfos(userId: userId);
      await _apiClient.request<Map<String, dynamic>>(
        endpoint,
        decoder: (json) => json as Map<String, dynamic>,
        allowEmptyBody: false,
      );
    } catch (e) {
      // Plan infos 失败不阻塞，使用默认数据
    }
  }

  Future<void> _fetchCurrentSubscription(String? userId) async {
    try {
      final result = await _userService.fetchCurrentSubscription();
      final data = result['data'] as Map<String, dynamic>?;
      final subscription = data?['subscription'] as Map<String, dynamic>?;
      
      if (subscription != null) {
        _currentPlanType = subscription['planType'] as String?;
        _currentBillingCycle = subscription['billingCycle'] as String?;
        _isBasicUser = _currentPlanType?.toLowerCase() == 'basic' || _currentPlanType == null;
        _pendingChange = subscription['pendingChanges'] as Map<String, dynamic>?;
        
        final endDateStr = subscription['endDate'] as String? ?? 
                          subscription['nextBillingDate'] as String?;
        if (endDateStr != null) {
          try {
            _currentSubscriptionEndDate = DateTime.parse(endDateStr);
          } catch (_) {}
        }
        
        // 选中对应的计划和周期
        if (_isPendingEffective(_pendingChange)) {
          _selectPlanFromPending();
        } else if (_currentPlanType != null && _currentPlanType!.toLowerCase() != 'basic') {
          _selectCurrentPlan();
        }
      } else {
        _isBasicUser = true;
      }
      
      if (mounted) setState(() {});
    } catch (e) {
      _isBasicUser = true;
      if (mounted) setState(() {});
    }
  }

  bool _isPendingEffective(Map<String, dynamic>? pending) {
    if (pending == null) return false;
    final effectiveDate = pending['effectiveDate'] as String?;
    if (effectiveDate == null) return false;
    try {
      final date = DateTime.parse(effectiveDate);
      return date.isBefore(DateTime.now()) || date.isAtSameMomentAs(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  void _selectPlanFromPending() {
    if (_pendingChange == null) return;
    final planType = _pendingChange!['planType'] as String?;
    final billingCycle = _pendingChange!['billingCycle'] as String?;
    
    if (planType != null) {
      final index = _getPlanIndex(planType);
      if (index >= 0) _selectedPlanIndex = index;
    }
    
    if (billingCycle != null) {
      final cycle = _mapBackendCycle(billingCycle);
      if (cycle != null) _selectedCycle = cycle;
    }
  }

  void _selectCurrentPlan() {
    if (_currentPlanType != null) {
      final index = _getPlanIndex(_currentPlanType!);
      if (index >= 0) _selectedPlanIndex = index;
    }
    
    if (_currentBillingCycle != null) {
      final cycle = _mapBackendCycle(_currentBillingCycle!);
      if (cycle != null) _selectedCycle = cycle;
    }
  }

  int _getPlanIndex(String planType) {
    switch (planType.toLowerCase()) {
      case 'future': return 0;
      case 'pro': return 1;
      case 'premium': return 2;
      default: return -1;
    }
  }

  _BillingCycle? _mapBackendCycle(String cycle) {
    switch (cycle.toLowerCase()) {
      case 'monthly': return _BillingCycle.monthly;
      case 'yearly':
      case 'annual': return _BillingCycle.annual;
      default: return null;
    }
  }

  String _mapPlanToBackendType(String planId) {
    switch (planId) {
      case 'essential': return 'future';
      case 'plus': return 'pro';
      case 'ultimate': return 'premium';
      default: return planId;
    }
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    
    try {
      final userId = TokenManager.shared.userId;
      await _fetchCurrentSubscription(userId);
    } catch (e) {
      if (mounted) _showError('刷新失败: $e');
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  Future<void> _handleSubscribe() async {
    if (_isSubmitting) return;
    
    try {
      setState(() => _isSubmitting = true);
      
      final plan = _plans[_selectedPlanIndex];
      final backendPlanType = _mapPlanToBackendType(plan.id);
      final billingCycle = _selectedCycle == _BillingCycle.monthly ? 'monthly' : 'yearly';
      
      _showLoading();
      
      String? paymentUrl;
      
      if (_isBasicUser) {
        // 新用户创建订阅
        final result = await _apiClient.request<Map<String, dynamic>>(
          Api.paymentCreateRecurringPlan(),
          body: {
            'currency': plan.currency,
            'plan_type': backendPlanType,
            'billing_cycle': billingCycle,
          },
          decoder: (json) => json as Map<String, dynamic>,
          allowEmptyBody: false,
        );
        paymentUrl = result['currentPaymentLink'] as String?;
      } else {
        // 付费用户更改计划
        final result = await _apiClient.request<Map<String, dynamic>>(
          Api.subscriptionChangePlan(),
          body: {
            'currency': plan.currency,
            'plan_type': backendPlanType,
            'billing_cycle': billingCycle,
          },
          decoder: (json) => json as Map<String, dynamic>,
          allowEmptyBody: false,
        );
        paymentUrl = result['currentPaymentLink'] as String? ?? 
                    result['paymentLink'] as String?;
      }
      
      if (!mounted) return;
      _hideLoading();
      
      if (paymentUrl != null && paymentUrl.isNotEmpty) {
        // 打开支付页面
        final uri = Uri.parse(paymentUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          // 等待用户完成支付后刷新
          await Future.delayed(const Duration(seconds: 2));
          await _handleRefresh();
        } else {
          throw Exception('无法打开支付链接');
        }
      } else {
        // 无需支付（如降级），直接刷新
        await _handleRefresh();
        if (mounted) _showSuccess('订阅已更新');
      }
    } catch (e) {
      if (!mounted) return;
      _hideLoading();
      _showError('订阅失败: $e');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _handleResubscribe() async {
    if (_isSubmitting) return;
    
    try {
      setState(() => _isSubmitting = true);
      _showLoading();
      
      await _userService.resubscribe();
      
      if (!mounted) return;
      _hideLoading();
      await _handleRefresh();
      
      if (mounted) _showSuccess('重新订阅成功');
    } catch (e) {
      if (!mounted) return;
      _hideLoading();
      _showError('重新订阅失败: $e');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _performCancelSubscription() async {
    try {
      _showLoading();
      await _userService.cancelSubscription();
      
      if (!mounted) return;
      _hideLoading();
      await _handleRefresh();
      
      if (mounted) _showSuccess('取消订阅成功');
    } catch (e) {
      if (!mounted) return;
      _hideLoading();
      _showError('取消订阅失败: $e');
    }
  }

  void _showLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
  }

  void _hideLoading() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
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
            colors: [Color(0xFF151E3D), Color(0xFF0A091A)],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      pinned: false,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    CupertinoSliverRefreshControl(onRefresh: _handleRefresh),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.subscriptionHeaderTitle,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(height: 24),
                            _buildBillingToggle(l10n),
                            const SizedBox(height: 18),
                            _buildTrialBanner(l10n),
                          ],
                        ),
                      ),
                    ),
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
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 32),
                            _buildSubscribeButton(l10n),
                            const SizedBox(height: 20),
                            Text(
                              l10n.subscriptionFeaturesHeader,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.8)),
                            ),
                            const SizedBox(height: 12),
                            _buildFeatureTable(l10n),
                            const SizedBox(height: 24),
                            if (!_isBasicUser && (_pendingChange == null || _pendingChange!['changeType'] != 'cancel')) 
                              _buildCancelButton(l10n),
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
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.35), width: 1)),
      ),
      child: Row(
        children: [
          _buildToggleButton(l10n.billingMonthly, _selectedCycle == _BillingCycle.monthly,
              () => setState(() => _selectedCycle = _BillingCycle.monthly)),
          const SizedBox(width: 24),
          _buildToggleButton(l10n.billingAnnually, _selectedCycle == _BillingCycle.annual,
              () => setState(() => _selectedCycle = _BillingCycle.annual)),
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
          border: Border(bottom: BorderSide(color: isSelected ? const Color(0xFF3D8AFF) : Colors.transparent, width: 3)),
        ),
        child: Text(
          text,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6)),
        ),
      ),
    );
  }

  Widget _buildTrialBanner(AppLocalizations l10n) {
    // 检查是否是当前订阅计划（未取消，没有等待中的变更）
    final bool showCurrentPlan = !_isBasicUser && 
                                  _currentPlanType != null && 
                                  _pendingChange == null;
    
    return Container(
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(colors: [Color(0xFF4F2CF6), Color(0xFFF9488D)]),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            showCurrentPlan ? Icons.check_circle : Icons.access_time, 
            color: Colors.white, 
            size: 18
          ),
          const SizedBox(width: 8),
          Text(
            showCurrentPlan
                ? '当前计划：${_plans[_selectedPlanIndex].name}'
                : '${l10n.trialBannerPrefix} ${_plans[_selectedPlanIndex].name} ${l10n.trialBannerSuffix}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(_PlanData plan, bool isSelected) {
    final price = _selectedCycle == _BillingCycle.monthly ? plan.monthlyPrice : plan.yearlyPrice;
    final period = _selectedCycle == _BillingCycle.monthly ? 'Month' : 'Year';
    final dailyCost = _selectedCycle == _BillingCycle.monthly ? price / 30 : price / 365;
    
    // 检查是否是当前订阅的计划
    final bool isCurrentPlan = !_isBasicUser && 
                                _currentPlanType != null && 
                                plan.id == _currentPlanType?.toLowerCase() &&
                                _pendingChange == null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      padding: isSelected ? const EdgeInsets.all(2) : EdgeInsets.zero,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: isSelected ? const LinearGradient(colors: [Color(0xFF5421E6), Color(0xFFF9488D)]) : null,
        border: isSelected ? null : Border.all(width: 1.2, color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isSelected ? 10 : 12),
          color: isSelected ? const Color(0xFF0A091A) : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    plan.name, 
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.w600, 
                      color: isSelected ? Colors.white : const Color(0xFF4CD964)
                    )
                  ),
                ),
                if (isCurrentPlan)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CD964).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFF4CD964), width: 1),
                    ),
                    child: const Text(
                      '当前',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4CD964),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: '${plan.currency} ${price.toStringAsFixed(2)}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : const Color(0xFF4CD964))),
                  TextSpan(text: ' / $period', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : const Color(0xFF4CD964))),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text('Daily cost is only ≈ ${plan.currency} ${dailyCost.toStringAsFixed(2)}', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscribeButton(AppLocalizations l10n) {
    String buttonText;
    VoidCallback? onPressed;
    
    if (_pendingChange != null && !_isPendingEffective(_pendingChange)) {
      final changeType = _pendingChange!['changeType'] as String?;
      if (changeType == 'cancel') {
        buttonText = '重新订阅';
        onPressed = _isSubmitting ? null : _handleResubscribe;
      } else {
        buttonText = '等待更新中';
        onPressed = _isSubmitting ? null : _handleRefresh;
      }
    } else {
      buttonText = _isBasicUser ? l10n.subscriptionCtaSubscribeNow : l10n.subscriptionCtaChangeSubscription;
      onPressed = _isSubmitting ? null : _handleSubscribe;
    }
    
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(colors: [Color(0xFF3D8AFF), Color(0xFF6C5CE7)]),
        boxShadow: [BoxShadow(color: const Color(0xFF3D8AFF).withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(buttonText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
    );
  }

  Widget _buildFeatureTable(AppLocalizations l10n) {
    final features = _getFeatures(l10n);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withValues(alpha: 0.07),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 30,
            child: Column(children: features.map((f) => _buildFeatureTitleCell(f.title)).toList()),
          ),
          ..._plans.asMap().entries.map((entry) {
            final index = entry.key;
            final plan = entry.value;
            final isSelected = index == _selectedPlanIndex;
            return Expanded(flex: 23, child: _buildPlanColumn(plan, isSelected, features));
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
      child: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.75)), textAlign: TextAlign.center),
    );
  }

  Widget _buildPlanColumn(_PlanData plan, bool isSelected, List<_FeatureRow> features) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: isSelected ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5A2CF0), Color(0xFFF15494)]) : null,
        color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
        border: isSelected ? null : Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Opacity(
        opacity: isSelected ? 1.0 : 0.45,
        child: Column(
          children: features.map((f) {
            final value = f.values[plan.id] ?? '–';
            return Container(
              height: 56,
              alignment: Alignment.center,
              child: Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white), textAlign: TextAlign.center),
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
        onPressed: () => _showCancelConfirmation(l10n),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white.withValues(alpha: 0.5),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        ),
        child: Text(l10n.subscriptionCancelButton, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _showCancelConfirmation(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2E),
        title: Text(l10n.subscriptionCancelConfirmTitle, style: const TextStyle(color: Colors.white)),
        content: Text(l10n.subscriptionCancelConfirmMessage, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.subscriptionCancelConfirmCancel)),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performCancelSubscription();
            },
            child: Text(l10n.subscriptionCancelConfirmOk, style: const TextStyle(color: Colors.red)),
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

  const _PlanData({required this.id, required this.name, required this.monthlyPrice, required this.yearlyPrice, required this.currency});
}

class _FeatureRow {
  final String title;
  final Map<String, String> values;

  const _FeatureRow({required this.title, required this.values});
}
