import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../models/strategy_models.dart';
import '../services/strategy_service.dart';
import 'strategy_execution_page.dart';

/// 策略编辑页面 - 对齐 iOS StrategyEditViewController
class StrategyEditPage extends StatefulWidget {
  const StrategyEditPage({
    super.key,
    required this.strategyInfo,
  });

  final StrategyInfo strategyInfo;

  @override
  State<StrategyEditPage> createState() => _StrategyEditPageState();
}

class _StrategyEditPageState extends State<StrategyEditPage> {
  late TextEditingController _nameController;
  late TextEditingController _stockSearchController;
  late TextEditingController _quantityController;
  late List<Strategylet> _strategyItems;
  late List<StrategyStock> _currentAssets;

  // 搜索结果
  List<StockSearchResult> _searchResults = [];
  Timer? _searchDebounce;

  // 条件保存状态
  final Map<String, bool> _savedConditions = {};
  final Map<String, bool> _dirtyConditions = {};
  final Map<String, TextEditingController> _conditionControllers = {};

  // 加载状态
  bool _isSavingCondition = false;

  @override
  void initState() {
    super.initState();
    _stockSearchController = TextEditingController();
    _quantityController = TextEditingController();
    _strategyItems = List.from(widget.strategyInfo.items);

    // 从 strategyInfo 中提取资产
    _currentAssets = _extractAssetsFromStrategy();

    // 初始化策略名称控制器（稍后设置文本）
    _nameController = TextEditingController();

    // 初始化条件控制器
    _initConditionControllers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 在这里设置默认名称，因为需要访问 BuildContext
    if (_nameController.text.isEmpty) {
      _nameController.text = _generateDefaultName();
    }
  }

  /// 生成默认策略名称（对齐iOS）
  String _generateDefaultName() {
    if (widget.strategyInfo.name != null && widget.strategyInfo.name!.isNotEmpty) {
      return widget.strategyInfo.name!;
    }

    // 对齐iOS: "策略 - 股票代码"
    final headerStock = widget.strategyInfo.headerStock;
    if (headerStock?.symbol != null && headerStock!.symbol!.isNotEmpty) {
      final l10n = AppLocalizations.of(context);
      if (l10n != null) {
        return '${l10n.strategyDefaultName} - ${headerStock.symbol}';
      }
    }

    return '';
  }

  List<StrategyStock> _extractAssetsFromStrategy() {
    final assets = <StrategyStock>[];
    final seenSymbols = <String>{};
    for (final item in widget.strategyInfo.items) {
      final stocks = item.action?.stocks ?? [];
      for (final stock in stocks) {
        if (stock.symbol != null && !seenSymbols.contains(stock.symbol)) {
          assets.add(stock);
          seenSymbols.add(stock.symbol!);
        }
      }
    }
    return assets;
  }

  void _initConditionControllers() {
    for (int i = 0; i < _strategyItems.length; i++) {
      final item = _strategyItems[i];
      final conditionId = _getConditionId(item, i);
      String text = item.conditionsNaturalLanguage ?? '';
      if (text.isEmpty && item.conditions.isNotEmpty) {
        text = item.conditions.map((c) => c.renderedText).join('\n');
      }
      _conditionControllers[conditionId] = TextEditingController(text: text);
      // 模板条件默认为已保存
      if (text.isNotEmpty) {
        _savedConditions[conditionId] = true;
      }
    }
  }

  String _getConditionId(Strategylet item, int index) {
    final key = item.action?.key?.trim().toLowerCase();
    if (key != null && key.isNotEmpty) {
      return key;
    }
    return 'idx_$index';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _stockSearchController.dispose();
    _quantityController.dispose();
    _searchDebounce?.cancel();
    for (final controller in _conditionControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // 搜索股票
  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;

      try {
        final results = await StrategyService().searchStocks(query: query);
        if (mounted) {
          setState(() => _searchResults = results);
        }
      } catch (e) {
        debugPrint('Search stocks error: $e');
        if (mounted) {
          setState(() => _searchResults = []);
        }
      }
    });
  }

  // 选择搜索结果
  void _onSelectStock(StockSearchResult stock) {
    _stockSearchController.text = stock.symbol;
    setState(() {
      _searchResults = [];
    });
  }

  // 添加资产
  void _addAsset() {
    final symbol = _stockSearchController.text.trim();
    final qtyText = _quantityController.text.trim();

    if (symbol.isEmpty) return;

    final qty = double.tryParse(qtyText) ?? 0;
    if (qty <= 0) return;

    // 检查是否已存在
    if (_currentAssets.any((a) => a.symbol == symbol)) {
      return;
    }

    setState(() {
      _currentAssets.add(StrategyStock(
        symbol: symbol,
        quantity: qty,
        region: null,
      ));
      _stockSearchController.clear();
      _quantityController.clear();
    });
  }

  // 移除资产
  void _removeAsset(int index) {
    setState(() {
      _currentAssets.removeAt(index);
    });
  }

  // 数量增减
  void _incrementQuantity() {
    final current = int.tryParse(_quantityController.text) ?? 0;
    _quantityController.text = (current + 1).toString();
  }

  void _decrementQuantity() {
    final current = int.tryParse(_quantityController.text) ?? 0;
    if (current > 0) {
      _quantityController.text = (current - 1).toString();
    }
  }

  // 保存条件
  Future<void> _saveCondition(String conditionId, int index) async {
    final controller = _conditionControllers[conditionId];
    if (controller == null) return;

    final sentence = controller.text.trim();
    if (sentence.isEmpty) return;

    setState(() => _isSavingCondition = true);

    try {
      final result = await StrategyService().analyseCondition(
        chatId: null,
        sentence: sentence,
      );

      if (mounted && result != null) {
        setState(() {
          // 更新条件文本
          controller.text = result.conditionsNaturalLanguage ?? sentence;
          _savedConditions[conditionId] = true;
          _dirtyConditions[conditionId] = false;
          _isSavingCondition = false;
        });
      }
    } catch (e) {
      debugPrint('Save condition error: $e');
      if (mounted) {
        setState(() => _isSavingCondition = false);
        _showErrorSnackBar(AppLocalizations.of(context)!.strategyEditErrorSaveFailed);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // 条件文本变化
  void _onConditionChanged(String conditionId, String text) {
    setState(() {
      _dirtyConditions[conditionId] = true;
    });
  }

  // 删除策略项
  void _removeStrategyItem(int index) {
    final item = _strategyItems[index];
    final conditionId = _getConditionId(item, index);

    setState(() {
      _strategyItems.removeAt(index);
      _conditionControllers.remove(conditionId);
      _savedConditions.remove(conditionId);
      _dirtyConditions.remove(conditionId);
    });
  }

  // 添加动作
  void _showAddActionSheet() {
    final l10n = AppLocalizations.of(context)!;
    final existingKeys = _strategyItems
        .map((item) => item.action?.key?.toLowerCase())
        .whereType<String>()
        .toSet();

    final options = [
      ('buy', l10n.strategyActionBuy),
      ('sell', l10n.strategyActionSell),
      ('take_profit', l10n.strategyActionTakeProfit),
      ('stop_loss', l10n.strategyActionStopLoss),
    ];

    final available = options.where((o) => !existingKeys.contains(o.$1)).toList();

    if (available.isEmpty) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2C2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in available)
              ListTile(
                title: Text(
                  option.$2,
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _addAction(option.$1, option.$2);
                },
              ),
            ListTile(
              title: Text(
                l10n.commonCancel,
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _addAction(String key, String label) {
    final newItem = Strategylet(
      conditionsNaturalLanguage: null,
      conditions: [],
      action: StrategyAction(key: key, label: label, stocks: []),
    );
    final index = _strategyItems.length;
    final conditionId = _getConditionId(newItem, index);

    setState(() {
      _strategyItems.add(newItem);
      _conditionControllers[conditionId] = TextEditingController();
    });
  }

  // 更改动作类型
  void _showChangeActionSheet(int index) {
    final l10n = AppLocalizations.of(context)!;
    final options = [
      ('buy', l10n.strategyActionBuy),
      ('sell', l10n.strategyActionSell),
      ('take_profit', l10n.strategyActionTakeProfit),
      ('stop_loss', l10n.strategyActionStopLoss),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2C2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              ListTile(
                title: Text(
                  option.$2,
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _updateAction(index, option.$1, option.$2);
                },
              ),
            ListTile(
              title: Text(
                l10n.commonCancel,
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _updateAction(int index, String key, String label) {
    final oldItem = _strategyItems[index];
    final oldConditionId = _getConditionId(oldItem, index);

    final newAction = StrategyAction(
      key: key,
      label: label,
      stocks: oldItem.action?.stocks ?? [],
    );

    final newItem = Strategylet(
      conditionsNaturalLanguage: oldItem.conditionsNaturalLanguage,
      conditions: oldItem.conditions,
      action: newAction,
    );

    final newConditionId = _getConditionId(newItem, index);

    setState(() {
      _strategyItems[index] = newItem;
      // 迁移控制器
      if (oldConditionId != newConditionId) {
        final controller = _conditionControllers.remove(oldConditionId);
        if (controller != null) {
          _conditionControllers[newConditionId] = controller;
        }
        _savedConditions[newConditionId] = _savedConditions.remove(oldConditionId) ?? false;
        _dirtyConditions[newConditionId] = _dirtyConditions.remove(oldConditionId) ?? false;
      }
    });
  }

  bool _canProceed() {
    final hasName = _nameController.text.isNotEmpty;
    final hasAssets = _currentAssets.isNotEmpty;
    final hasStrategies = _strategyItems.isNotEmpty;
    return hasName && hasAssets && hasStrategies;
  }

  void _onNextTapped() {
    // 构建更新后的 StrategyInfo
    final updatedInfo = StrategyInfo(
      strategyId: widget.strategyInfo.strategyId,
      name: _nameController.text,
      items: _strategyItems,
    );

    // 导航到策略执行页面
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StrategyExecutionPage(
          strategyInfo: updatedInfo,
          assets: _currentAssets,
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
        automaticallyImplyLeading: false,
        title: Text(
          l10n.strategyAgentTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 策略名称
                        _buildNameSection(l10n),
                        const SizedBox(height: 24),

                        // 资产部分
                        _buildAssetsSection(l10n),
                        const SizedBox(height: 24),

                        // 策略条件部分
                        _buildStrategiesSection(l10n),
                        const SizedBox(height: 24),

                        // 添加动作按钮
                        _buildAddActionButton(l10n),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),

                // 底部按钮
                _buildBottomButtons(l10n),
              ],
            ),
          ),

          // 加载遮罩
          if (_isSavingCondition)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNameSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.strategyEditFieldStrategyName,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2E),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade700),
          ),
          child: TextField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              border: InputBorder.none,
              suffixIcon: IconButton(
                icon: const Icon(Icons.edit, color: Colors.grey, size: 20),
                onPressed: () {
                  // 聚焦输入框
                },
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _buildAssetsSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标题行
        Row(
          children: [
            Image.asset(
              'assets/icons/ic_history.png',
              width: 20,
              height: 20,
              color: Colors.purple,
            ),
            const SizedBox(width: 8),
            Text(
              l10n.strategyEditSectionAssets,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 资产容器
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0D0D0D),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 股票搜索
              Text(
                l10n.strategyEditFieldStock,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 8),
              _buildSearchField(l10n),
              const SizedBox(height: 16),

              // 数量
              Text(
                l10n.strategyEditFieldQuantity,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 8),
              _buildQuantityRow(l10n),

              // 已添加的资产列表
              if (_currentAssets.isNotEmpty) ...[
                const SizedBox(height: 16),
                for (int i = 0; i < _currentAssets.length; i++)
                  _buildAssetRow(_currentAssets[i], i, l10n),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField(AppLocalizations l10n) {
    return Column(
      children: [
        TextField(
          controller: _stockSearchController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF2C2C2E),
            hintText: l10n.strategyEditPlaceholderSearchAssets,
            hintStyle: const TextStyle(color: Colors.grey),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade700),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade700),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.blue),
            ),
          ),
          onChanged: _onSearchChanged,
        ),

        // 搜索结果列表
        if (_searchResults.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final stock = _searchResults[index];
                return ListTile(
                  dense: true,
                  title: Row(
                    children: [
                      Text(
                        stock.symbol.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (stock.exchange != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade800,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            stock.exchange!,
                            style: const TextStyle(color: Colors.grey, fontSize: 10),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    stock.name ?? '',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  onTap: () => _onSelectStock(stock),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildQuantityRow(AppLocalizations l10n) {
    return Row(
      children: [
        // 数量控制
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF2C2C2E),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade700),
            ),
            child: Row(
              children: [
                // 减号
                IconButton(
                  icon: const Icon(Icons.remove, color: Colors.grey),
                  onPressed: _decrementQuantity,
                ),
                // 输入框
                Expanded(
                  child: TextField(
                    controller: _quantityController,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: l10n.strategyEditPlaceholderEnterQuantity,
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                // 加号
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white),
                  onPressed: _incrementQuantity,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        // 股数标签
        Text(
          l10n.strategyEditFieldShares,
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(width: 8),
        // 添加按钮
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.add, color: Colors.white, size: 20),
            onPressed: _addAsset,
          ),
        ),
      ],
    );
  }

  Widget _buildAssetRow(StrategyStock asset, int index, AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l10n.strategyEditAssetSharesFormat(asset.quantityInt, asset.symbol ?? ''),
            style: const TextStyle(color: Colors.white),
          ),
          GestureDetector(
            onTap: () => _removeAsset(index),
            child: const Icon(Icons.cancel, color: Colors.grey, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildStrategiesSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < _strategyItems.length; i++) ...[
          _buildStrategyCard(_strategyItems[i], i, l10n),
          if (i < _strategyItems.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildStrategyCard(Strategylet item, int index, AppLocalizations l10n) {
    final action = item.action;
    final actionKey = action?.key?.toLowerCase() ?? '';
    final actionLabel = action?.label ?? action?.key ?? 'Action';
    final conditionId = _getConditionId(item, index);
    final controller = _conditionControllers[conditionId];
    final isSaved = _savedConditions[conditionId] ?? false;
    final isDirty = _dirtyConditions[conditionId] ?? false;

    // 确定边框和标签颜色
    final (borderColor, labelBgColor, labelTextColor, arrowIcon) = switch (actionKey) {
      'buy' => (Colors.purple, Colors.purple, Colors.white, Icons.arrow_back),
      'sell' => (const Color(0xFF25A750), const Color(0xFFF53636), Colors.white, Icons.arrow_forward),
      'take_profit' => (const Color(0xFF25A750), const Color(0xFF25A750), Colors.white, Icons.arrow_forward),
      'stop_loss' => (Colors.orange, Colors.orange, Colors.white, Icons.arrow_forward),
      _ => (Colors.grey, Colors.grey, Colors.white, Icons.arrow_forward),
    };

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D0D0D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头部
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 动作标签
                GestureDetector(
                  onTap: () => _showChangeActionSheet(index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: labelBgColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(arrowIcon, color: labelTextColor, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          actionLabel,
                          style: TextStyle(
                            color: labelTextColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // 删除按钮
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.grey),
                  onPressed: () => _removeStrategyItem(index),
                ),
              ],
            ),
          ),

          // 条件文本
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    maxLines: null,
                    style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
                    decoration: InputDecoration(
                      hintText: l10n.strategyConditionPlaceholder,
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    onChanged: (text) => _onConditionChanged(conditionId, text),
                  ),
                  // 保存按钮
                  if (isDirty || !isSaved) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _saveCondition(conditionId, index),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          l10n.commonSave,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddActionButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton(
        onPressed: _showAddActionSheet,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          l10n.strategyActionAdd,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C1E),
        border: Border(top: BorderSide(color: Color(0xFF2C2C2E))),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                // TODO: Quick Test
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.grey),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                l10n.strategyActionQuickTest,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _canProceed() ? _onNextTapped : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _canProceed() ? const Color(0xFF3399FF) : const Color(0xFF2C2C2E),
                disabledBackgroundColor: const Color(0xFF2C2C2E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                l10n.commonNext,
                style: TextStyle(
                  color: _canProceed() ? Colors.white : Colors.grey,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
