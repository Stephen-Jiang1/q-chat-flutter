import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../models/strategy_models.dart';
import '../models/portfolio_models.dart';
import '../services/strategy_service.dart';

/// 策略执行页面 - 对齐 iOS StrategyExecutionViewController
class StrategyExecutionPage extends StatefulWidget {
  const StrategyExecutionPage({
    super.key,
    required this.strategyInfo,
    required this.assets,
  });

  final StrategyInfo strategyInfo;
  final List<StrategyStock> assets;

  @override
  State<StrategyExecutionPage> createState() => _StrategyExecutionPageState();
}

class _StrategyExecutionPageState extends State<StrategyExecutionPage> {
  late TextEditingController _amountController;

  // 数据
  List<Portfolio> _portfolios = [];
  Portfolio? _selectedPortfolio;
  double _estimatedMinCash = 0;
  Map<String, double> _prices = {};
  String _tradeCurrency = 'HKD';
  String _inputCurrency = 'HKD';
  bool _hasUserSelectedInputCurrency = false;

  // 常量
  static const double _usdCurrencyRate = 7.8;

  // 加载状态
  bool _isLoading = true;
  bool _isCreating = false;
  String? _warningMessage;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _amountController.addListener(_onAmountChanged);
    _fetchData();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);

    try {
      // 获取组合列表
      await _fetchPortfolios();

      // 获取股票价格并计算预计资金
      await _fetchPricesAndEstimate();
    } catch (e) {
      debugPrint('Fetch data error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchPortfolios() async {
    try {
      // 对齐iOS: 传入 fields 参数获取账户详情（包括购买力）
      final portfolios = await StrategyService().getPortfolios(
        fields: ['account_summary'],
      );
      debugPrint('[StrategyExecution] Fetched ${portfolios.length} portfolios');
      if (mounted) {
        setState(() {
          _portfolios = portfolios;
          if (portfolios.isNotEmpty) {
            _selectedPortfolio = portfolios.first;
          }
        });
      }
    } catch (e) {
      debugPrint('Fetch portfolios error: $e');
    }
  }

  Future<void> _fetchPricesAndEstimate() async {
    if (widget.assets.isEmpty) return;

    try {
      // 对齐iOS: 逐个获取价格，避免批量请求导致API错误
      final allPrices = <String, double>{};
      
      for (final asset in widget.assets) {
        final symbol = asset.symbol;
        if (symbol != null && symbol.isNotEmpty) {
          final normalizedSymbol = _normalizeSymbol(symbol);
          try {
            debugPrint('[StrategyExecution] Fetching price for: $normalizedSymbol (original: $symbol)');
            final prices = await StrategyService().getStockPrices([normalizedSymbol]);
            for (final entry in prices.entries) {
              allPrices[entry.key] = entry.value;
            }
          } catch (e) {
            debugPrint('[StrategyExecution] Error fetching price for $normalizedSymbol: $e');
          }
        }
      }

      debugPrint('[StrategyExecution] All prices fetched: $allPrices');

      // 计算总金额 - 对齐iOS逻辑
      double totalHKD = 0;  // 用于验证的总额（统一转为HKD）
      double totalOriginal = 0;  // 显示的总额（原始币种）
      String? originalCurrency;
      bool isMixed = false;

      for (final asset in widget.assets) {
        final symbol = asset.symbol;
        if (symbol != null) {
          final normalizedSymbol = _normalizeSymbol(symbol);
          if (allPrices.containsKey(normalizedSymbol)) {
            final price = allPrices[normalizedSymbol]!;
            final quantity = asset.quantity ?? 0;
            
            // 判断币种
            final isHK = normalizedSymbol.toUpperCase().endsWith('.HK');
            final currency = isHK ? 'HKD' : 'USD';
            
            // 验证总额（转为HKD）
            final rate = (currency == 'USD') ? _usdCurrencyRate : 1.0;
            totalHKD += price * quantity * rate;
            
            // 显示总额（原始币种）
            if (originalCurrency == null) {
              originalCurrency = currency;
              totalOriginal += price * quantity;
            } else if (originalCurrency == currency) {
              totalOriginal += price * quantity;
            } else {
              isMixed = true;
            }
            
            debugPrint('[StrategyExecution] $symbol ($currency): $quantity x $price = ${quantity * price}');
          } else {
            debugPrint('[StrategyExecution] No price found for $symbol (normalized: $normalizedSymbol)');
          }
        }
      }

      debugPrint('[StrategyExecution] Total HKD: $totalHKD, Original: $totalOriginal, Currency: $originalCurrency, Mixed: $isMixed');

      if (mounted) {
        setState(() {
          _prices = allPrices;
          // 如果币种混合，使用HKD；否则使用原始币种
          if (!isMixed && originalCurrency != null) {
            _estimatedMinCash = totalOriginal;
            _tradeCurrency = originalCurrency;
          } else {
            _estimatedMinCash = totalHKD;
            _tradeCurrency = 'HKD';
          }
          
          if (!_hasUserSelectedInputCurrency) {
            _inputCurrency = _tradeCurrency;
          }
        });
      }
    } catch (e) {
      debugPrint('Fetch prices error: $e');
    }
  }

  /// 标准化股票代码 - 对齐iOS逻辑
  /// 例如: 9988.hk -> 9988.HK, aapl -> AAPL
  String _normalizeSymbol(String symbol) {
    final lower = symbol.toLowerCase();
    if (lower.endsWith('.hk')) {
      return '${symbol.substring(0, symbol.length - 3)}.HK';
    } else if (lower.endsWith('.ss')) {
      return '${symbol.substring(0, symbol.length - 3)}.SS';
    } else {
      return symbol.toUpperCase();
    }
  }

  void _onAmountChanged() {
    _validateAmount();
  }

  void _validateAmount() {
    final text = _amountController.text.trim();
    if (text.isEmpty) {
      setState(() => _warningMessage = null);
      return;
    }

    final amount = double.tryParse(text);
    if (amount == null || amount <= 0) {
      setState(() => _warningMessage = null);
      return;
    }

    final l10n = AppLocalizations.of(context)!;

    // 将输入金额转换为交易币种进行比较
    final amountInTradeCurrency = _convertToTradeCurrency(amount);
    
    // 将预计资金转换为输入币种进行显示
    final estimatedInInputCurrency = _convertEstimatedCashToInputCurrency();

    if (_estimatedMinCash > 0 && amountInTradeCurrency < _estimatedMinCash) {
      // 低于预计所需资金 - 显示输入币种的金额
      final formattedAmount = _formatAmount(estimatedInInputCurrency);
      setState(() {
        _warningMessage = l10n.strategyExecutionWarningInsufficientForEstimatedRequired(
          formattedAmount,
          _inputCurrency,
        );
      });
    } else if (_selectedPortfolio != null) {
      // 检查是否超过购买力 - 对齐iOS，转为输入币种显示
      final buyingPower = _selectedPortfolio!.buyingPower ?? 0;
      final buyingPowerInInputCurrency = _convertBuyingPowerToInputCurrency(buyingPower);
      
      if (amountInTradeCurrency > buyingPower) {
        final formattedAmount = _formatAmount(buyingPowerInInputCurrency);
        setState(() {
          _warningMessage = l10n.strategyExecutionWarningInsufficientFundsAvailable(
            formattedAmount,
            _inputCurrency,
          );
        });
      } else {
        setState(() => _warningMessage = null);
      }
    } else {
      setState(() => _warningMessage = null);
    }
  }

  /// 将购买力转换为输入币种
  double _convertBuyingPowerToInputCurrency(double buyingPower) {
    // 购买力的币种从portfolio.currency获取，这里简化处理，假设与tradeCurrency相同
    if (_tradeCurrency == _inputCurrency) return buyingPower;
    
    if (_tradeCurrency == 'HKD' && _inputCurrency == 'USD') {
      return buyingPower / _usdCurrencyRate;
    }
    if (_tradeCurrency == 'USD' && _inputCurrency == 'HKD') {
      return buyingPower * _usdCurrencyRate;
    }
    return buyingPower;
  }

  double _convertToTradeCurrency(double amount) {
    if (_inputCurrency == _tradeCurrency) return amount;
    if (_inputCurrency == 'USD' && _tradeCurrency == 'HKD') {
      return amount * _usdCurrencyRate;
    }
    if (_inputCurrency == 'HKD' && _tradeCurrency == 'USD') {
      return amount / _usdCurrencyRate;
    }
    return amount;
  }

  /// 将金额从交易币种转换为输入币种显示（用于预计最低资金）
  /// _estimatedMinCash 存储为 _tradeCurrency
  double _convertEstimatedCashToInputCurrency() {
    if (_estimatedMinCash <= 0) return 0;
    if (_tradeCurrency == _inputCurrency) return _estimatedMinCash;
    
    if (_tradeCurrency == 'HKD' && _inputCurrency == 'USD') {
      return _estimatedMinCash / _usdCurrencyRate;
    }
    if (_tradeCurrency == 'USD' && _inputCurrency == 'HKD') {
      return _estimatedMinCash * _usdCurrencyRate;
    }
    return _estimatedMinCash;
  }

  /// 格式化金额 - 对齐iOS显示格式
  /// iOS格式：$999,907.20 (带千位分隔符)
  String _formatAmount(double amount) {
    // 使用千位分隔符格式化
    final parts = amount.toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? parts[1] : '00';
    
    // 添加千位分隔符
    final buffer = StringBuffer();
    int count = 0;
    for (int i = intPart.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
      count++;
    }
    
    final formatted = buffer.toString().split('').reversed.join();
    return '\$$formatted.$decPart';
  }

  void _toggleCurrency() {
    setState(() {
      _inputCurrency = _inputCurrency == 'HKD' ? 'USD' : 'HKD';
      _hasUserSelectedInputCurrency = true;
    });
    _validateAmount();
  }

  bool _canRun() {
    if (_isCreating) return false;
    final text = _amountController.text.trim();
    if (text.isEmpty) return false;
    final amount = double.tryParse(text);
    if (amount == null || amount <= 0) return false;
    if (_selectedPortfolio == null) return false;
    return true;
  }

  Future<void> _runStrategy() async {
    if (!_canRun()) return;

    final l10n = AppLocalizations.of(context)!;
    final amount = double.parse(_amountController.text.trim());

    setState(() => _isCreating = true);

    try {
      // 对齐iOS：从portfolio获取mode（PAPER 或 LIVE）
      final mode = _selectedPortfolio?.mode ?? 'PAPER';
      
      await StrategyService().createStrategy(
        strategyInfo: widget.strategyInfo,
        portfolioId: _selectedPortfolio!.id,
        initialCash: amount,
        currency: _inputCurrency,
        mode: mode,
      );

      if (mounted) {
        setState(() => _isCreating = false);
        _showSuccessDialog(l10n.strategyExecutionSuccessCreated);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCreating = false);
        _showErrorDialog(l10n.strategyExecutionErrorCreateFailed(e.toString()));
      }
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2E),
        title: Text(
          AppLocalizations.of(context)!.commonSuccess,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(message, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // 关闭对话框
              Navigator.of(context).pop(); // 返回上一页
              Navigator.of(context).pop(); // 返回上上页
            },
            child: Text(AppLocalizations.of(context)!.commonOk),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2E),
        title: const Text('Error', style: TextStyle(color: Colors.white)),
        content: Text(message, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)!.commonOk),
          ),
        ],
      ),
    );
  }

  void _showPortfolioSelector() {
    final l10n = AppLocalizations.of(context)!;
    
    // 如果正在加载或者没有组合，可以显示加载状态或提示
    if (_portfolios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isLoading ? '加载中...' : '暂无可选组合'),
          backgroundColor: Colors.grey.shade800,
        ),
      );
      return;
    }
    
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2C2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题栏
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade800),
                ),
              ),
              child: Center(
                child: Text(
                  l10n.portfolioSelectTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            // 组合列表
            ...List.generate(_portfolios.length, (index) {
              final portfolio = _portfolios[index];
              final isSelected = _selectedPortfolio?.id == portfolio.id;
              return ListTile(
                title: Text(
                  portfolio.name,
                  style: TextStyle(
                    color: isSelected ? Colors.blue : Colors.white,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                subtitle: portfolio.mode != null
                    ? Text(
                        portfolio.mode!.toUpperCase(),
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      )
                    : null,
                trailing: isSelected
                    ? const Icon(Icons.check, color: Colors.blue)
                    : null,
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _selectedPortfolio = portfolio);
                  _validateAmount();
                },
              );
            }),
            // 取消按钮
            const SizedBox(height: 8),
            ListTile(
              title: Text(
                l10n.commonCancel,
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.strategyExecutionTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 组合选择
                          _buildPortfolioSection(l10n),
                          const SizedBox(height: 24),

                          // 预计最低资金
                          _buildEstimatedCashSection(l10n),
                          const SizedBox(height: 24),

                          // 初始资金
                          _buildInitialCashSection(l10n),

                          // 警告提示
                          if (_warningMessage != null) ...[
                            const SizedBox(height: 16),
                            _buildWarning(_warningMessage!),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // 运行按钮
                  _buildRunButton(l10n),
                ],
              ),
            ),
    );
  }

  Widget _buildPortfolioSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.strategyExecutionSectionPortfolio,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _showPortfolioSelector,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2E),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade700),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _selectedPortfolio?.name ?? l10n.portfolioSelectTitle,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 20),
                ],
              ),
            ),
          ),
        ),
        if (_selectedPortfolio != null) ...[
          const SizedBox(height: 8),
          Text(
            '${l10n.portfolioBuyingPower}$_inputCurrency ${_formatAmount(_selectedPortfolio!.buyingPower ?? 0)}',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildEstimatedCashSection(AppLocalizations l10n) {
    // 构建资产明细文本，对齐iOS格式: "9988.HK (100 x $164.8)"
    final assetDetails = <String>[];
    for (final asset in widget.assets) {
      final symbol = asset.symbol;
      if (symbol != null) {
        final normalizedSymbol = _normalizeSymbol(symbol);
        if (_prices.containsKey(normalizedSymbol)) {
          final price = _prices[normalizedSymbol]!;
          assetDetails.add('$symbol (${asset.quantityInt} x \$${price.toStringAsFixed(1)})');
        }
      }
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.strategyExecutionSectionEstimatedMinCash,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        // 预计最低资金 - 对齐iOS格式: "HKD $16,480.00"
        Row(
          children: [
            Expanded(
              child: Text(
                _estimatedMinCash > 0
                    ? '$_inputCurrency ${_formatAmount(_convertEstimatedCashToInputCurrency())}'
                    : '--',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // 币种切换按钮 - 对齐iOS位置
            IconButton(
              icon: const Icon(Icons.swap_horiz, color: Colors.grey, size: 24),
              onPressed: _toggleCurrency,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 4),
        // 显示资产详情 - 对齐iOS格式: "9988.HK (100 x $164.8)"
        if (assetDetails.isNotEmpty)
          Text(
            assetDetails.join('\n'),
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          )
        else
          Text(
            l10n.strategyExecutionDescBasedOnMarketPrices,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
      ],
    );
  }

  Widget _buildInitialCashSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.strategyExecutionSectionInitialCash,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2E),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade700),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: l10n.strategyExecutionPlaceholderEnterAmount,
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                ),
              ),
              // 币种标签 - 对齐iOS样式
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  _inputCurrency,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWarning(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.orange, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRunButton(AppLocalizations l10n) {
    final canRun = _canRun();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C1E),
        border: Border(top: BorderSide(color: Color(0xFF2C2C2E))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: ElevatedButton(
          onPressed: canRun && !_isCreating ? _runStrategy : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: canRun ? const Color(0xFF3399FF) : const Color(0xFF2C2C2E),
            disabledBackgroundColor: const Color(0xFF2C2C2E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
          child: _isCreating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  l10n.strategyExecutionButtonRun,
                  style: TextStyle(
                    color: canRun ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}
