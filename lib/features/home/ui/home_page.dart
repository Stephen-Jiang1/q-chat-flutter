import 'dart:async';

import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../chat/chat_service.dart';
import '../chat/sse_event.dart';
import '../chat/sse_stream.dart';
import '../models/hot_stocks_models.dart';
import '../services/home_service.dart';
import '../services/stocks_service.dart';

import 'home_tokens.dart';
import 'mixins/sse_event_handler_mixin.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chart_card.dart';
import 'widgets/data_tags.dart';
import 'widgets/hot_stocks_row.dart';
import 'widgets/input_bar.dart';
import 'widgets/region_toggle.dart';
import 'widgets/strategy_card.dart';
import 'widgets/technical_indicator_card.dart';
import 'widgets/support_resistance_card.dart';

enum HomeRegion { hk, us }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SSEEventHandlerMixin {
  HomeRegion _region = HomeRegion.hk;

  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  final ChatService _chatService = ChatService();
  String? _chatId;
  SSEStreamHandle? _stream;
  bool _isStreaming = false; // 是否正在流式输出

  final List<_FeedItem> _feed = <_FeedItem>[];
  int? _streamingAssistantIndex;

  // Plan相关状态
  final Map<String, PlanMessageData> _pendingPlanMessages = <String, PlanMessageData>{};
  int? _currentPlanIndex; // 当前plan bubble在_feed中的索引

  final StocksService _stocksService = StocksService();
  final HomeService _homeService = HomeService();
  List<HotStockItem> _allHotStocks = [];
  bool _isLoadingHotStocks = true;

  // 是否进入聊天模式（隐藏热门股票和偏好数据）
  bool _isChatMode = false;

  // 选中的热门股票和数据标签
  String? _selectedHotStockCode;
  String _selectedTagKey = 'rsi';

  int? _loadingBubbleIndex; // loading bubble 在 _feed 中的索引

  @override
  void initState() {
    super.initState();
    _loadHotStocks();
  }

  @override
  void dispose() {
    _stream?.cancel();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// 停止当前流
  void _stopStreaming() {
    _stream?.cancel();
    _stream = null;
    setState(() {
      _isStreaming = false;
      _removeLoadingBubble();
      _finalizeStreamingAssistant();
    });
    _scrollToBottom();
  }

  /// 移除 loading bubble
  void _removeLoadingBubble() {
    if (_loadingBubbleIndex != null) {
      final idx = _loadingBubbleIndex!;
      if (idx < _feed.length && _feed[idx].kind == _FeedItemKind.loading) {
        _feed.removeAt(idx);
        // 更新后续索引
        if (_streamingAssistantIndex != null && _streamingAssistantIndex! > idx) {
          _streamingAssistantIndex = _streamingAssistantIndex! - 1;
        }
        if (_currentPlanIndex != null && _currentPlanIndex! > idx) {
          _currentPlanIndex = _currentPlanIndex! - 1;
        }
      }
      _loadingBubbleIndex = null;
    }
  }

  /// 滚动到底部
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _loadHotStocks() async {
    try {
      final stocks = await _homeService.fetchHotStocksConfig();
      if (mounted) {
        setState(() {
          _allHotStocks = stocks;
          _isLoadingHotStocks = false;
          // 默认选中当前区域的第一只热门股票
          _updateDefaultSelection();
        });
      }
    } catch (e) {
      print('Failed to load hot stocks: $e');
      if (mounted) {
        setState(() {
          _isLoadingHotStocks = false;
        });
      }
    }
  }

  void _updateDefaultSelection() {
    final regionCode = _region == HomeRegion.hk ? 'HK' : 'US';
    final filteredStocks = _allHotStocks.where((s) => (s.region ?? '').toUpperCase() == regionCode).toList();
    if (filteredStocks.isNotEmpty && _selectedHotStockCode == null) {
      _selectedHotStockCode = filteredStocks.first.code;
      _updateAutoPrompt();
    }
  }

  void _updateAutoPrompt() {
    if (_selectedHotStockCode == null) return;

    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;

    // 获取标签显示名称
    final tagName = _getTagDisplayName(l10n, _selectedTagKey);
    
    // 获取股票代码（添加后缀）
    final stockCode = _region == HomeRegion.hk 
        ? '$_selectedHotStockCode.hk' 
        : _selectedHotStockCode!;
    
    // 生成提示文本（与iOS对齐）
    final lotText = _region == HomeRegion.hk ? '交易一手' : '交易一股';
    final prompt = '我想要一个关于$stockCode的$tagName策略 $lotText';
    
    _inputController.text = prompt;
  }

  String _getTagDisplayName(AppLocalizations l10n, String key) {
    switch (key) {
      case 'rsi': return l10n.homeTagRsi;
      case 'macd': return l10n.homeTagMacd;
      case 'price': return l10n.homeTagPrice;
      case 'volume': return l10n.homeTagVolume;
      case 'timer': return l10n.homeTagTimer;
      case 'timeOfDay': return l10n.homeTagTimeOfDay;
      case 'earnings': return l10n.homeTagEarnings;
      case 'bollingerBands': return l10n.homeTagBollingerBands;
      case 'activePattern': return l10n.homeTagActivePattern;
      default: return key;
    }
  }

  Future<void> _sendPrompt(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;

    FocusScope.of(context).unfocus();
    _inputController.clear();

    // 进入聊天模式：隐藏热门股票和偏好数据区域
    setState(() {
      _isChatMode = true;
    });

    _stream?.cancel();
    _stream = null;
    // 使用 mixin 提供的方法清空待处理状态
    clearPendingState();
    // 重置plan状态，确保新一轮对话的plan显示在最下方
    _pendingPlanMessages.clear();
    _currentPlanIndex = null;

    setState(() {
      _feed.add(_FeedItem.user(trimmed));
      // 添加 loading bubble
      _loadingBubbleIndex = _feed.length;
      _feed.add(_FeedItem.loading());
      // 对齐iOS：不提前创建streaming assistant，等message事件到达时再创建
      _streamingAssistantIndex = null;
      _isStreaming = true; // 开始流式输出
    });
    _scrollToBottom();

    try {
      final chatId = _chatId ?? await _chatService.createSession();
      _chatId = chatId;

      _stream = _chatService.streamMessage(
        chatId: chatId,
        prompt: trimmed,
        options: SSEStreamOptions.defaults,
        onEvent: (event) {
          if (!mounted) return;
          _handleSseEvent(event);
        },
      );
    } catch (e) {
      if (!mounted) return;
      // 不在聊天框显示错误，仅记录日志
      debugPrint('Stream error: $e');
      setState(() {
        _isStreaming = false;
        _finalizeStreamingAssistant();
      });
    }
  }

  void _handleSseEvent(SSEEvent event) {
    // 使用 mixin 提供的去重检查
    if (isEventProcessed(event)) return;

    switch (event.type) {
      case 'message_start':
        // 对齐iOS：message_start不创建气泡，等message事件到达时再创建
        return;

      case 'message':
        final delta = parseMessageDelta(event);
        if (delta == null || delta.isEmpty) return;
        setState(() {
          // 移除 loading bubble
          _removeLoadingBubble();
          // 对齐iOS：首次收到message时才创建assistant气泡
          if (_streamingAssistantIndex == null) {
            _streamingAssistantIndex = _feed.length;
            _feed.add(_FeedItem.assistant(delta, isStreaming: true));
          } else {
            _appendStreamingAssistantDelta(delta);
          }
        });
        _scrollToBottom();
        return;

      case 'plan':
        // 对齐iOS：解析plan数据，plan应该在message之前显示
        final planData = parsePlanData(event);
        if (planData == null) return;
        
        bool hasNewPlan = false;
        for (final entry in planData.entries) {
          final taskId = entry.key;
          // 如果是新的taskId，添加到pending中
          if (!_pendingPlanMessages.containsKey(taskId)) {
            _pendingPlanMessages[taskId] = entry.value;
            hasNewPlan = true;
          }
        }
        
        if (hasNewPlan) {
          setState(() {
            // 如果还没有plan bubble，创建一个
            if (_currentPlanIndex == null) {
              // Plan应该在用户消息之后，message之前
              // 如果message已经创建，在其之前插入；否则添加到末尾
              if (_streamingAssistantIndex != null) {
                _feed.insert(_streamingAssistantIndex!, _FeedItem.plan(Map.from(_pendingPlanMessages)));
                _currentPlanIndex = _streamingAssistantIndex;
                // 更新streaming assistant的索引
                _streamingAssistantIndex = _streamingAssistantIndex! + 1;
              } else {
                _currentPlanIndex = _feed.length;
                _feed.add(_FeedItem.plan(Map.from(_pendingPlanMessages)));
              }
            } else {
              // 更新现有的plan bubble
              _feed[_currentPlanIndex!] = _FeedItem.plan(Map.from(_pendingPlanMessages));
            }
          });
          _scrollToBottom();
        }
        return;

      case 'task_complete':
        // 对齐iOS：标记任务为完成，更新图标为绿色勾
        final taskId = parseTaskCompleteId(event);
        if (taskId != null && _pendingPlanMessages.containsKey(taskId)) {
          _pendingPlanMessages[taskId] = _pendingPlanMessages[taskId]!.copyWith(isCompleted: true);
          if (_currentPlanIndex != null) {
            setState(() {
              _feed[_currentPlanIndex!] = _FeedItem.plan(Map.from(_pendingPlanMessages));
            });
          }
        }
        return;

      case 'price_chart':
        handlePriceChartEvent(event);
        return;

      case 'technical_indicator':
        handleTechnicalIndicatorEvent(event);
        return;

      case 'support_and_resistance_level':
        handleSupportResistanceEvent(event);
        return;

      case 'strategy_info':
      case 'strategy_info_block':
        handleStrategyInfoEvent(event);
        return;

      case 'error':
        final msg = parseMessageDelta(event) ?? 'Unknown error';
        // 不在聊天框显示错误，仅记录日志
        debugPrint('Stream error event: $msg');
        setState(() {
          _isStreaming = false;
          _finalizeStreamingAssistant();
        });
        return;

      case 'message_end':
        // 对齐iOS：message_end时显示结构化内容（图表、指标等）
        _displayPendingStructuredContent();
        return;

      case 'complete':
        // 对齐iOS：complete时也显示结构化内容
        _displayPendingStructuredContent();
        return;

      default:
        return;
    }
  }

  /// 显示待处理的结构化内容（图表、技术指标、策略卡片等）
  void _displayPendingStructuredContent() {
    int? chartIndex;
    // 使用 mixin 提供的方法获取指标数据
    final indicatorGroupsSnapshot = getPendingIndicatorGroups();
    final indicatorStockSnapshot = pendingIndicatorStock ?? '';
    final indicatorTitleSnapshot = pendingIndicatorTitle;
    final indicatorTimeTextSnapshot = getPendingIndicatorTimeText();

    // 获取策略信息（如果有）
    _StrategyInfo? strategyInfo;
    if (pendingStrategyJson != null) {
      strategyInfo = _StrategyInfo.fromJson(pendingStrategyJson!);
    }

    setState(() {
      _isStreaming = false; // 流式输出完成
      _finalizeStreamingAssistant();

      // plan消息已经通过实时plan事件处理，不再在complete时处理

      if (pendingChartSymbol != null) {
        chartIndex = _feed.length;
        _feed.add(_FeedItem.chart(pendingChartSymbol!, data: const _ChartData.loading()));
      }

      if (indicatorGroupsSnapshot.isNotEmpty) {
        _feed.add(
          _FeedItem.indicators(
            stock: indicatorStockSnapshot,
            title: indicatorTitleSnapshot,
            timeText: indicatorTimeTextSnapshot,
            groups: indicatorGroupsSnapshot,
          ),
        );
      }

      if (pendingSupportResistance.isNotEmpty) {
        for (final data in pendingSupportResistance.values) {
          _feed.add(_FeedItem.supportResistance(data));
        }
      }

      if (strategyInfo != null) {
        _feed.add(_FeedItem.strategy(strategyInfo));
      }

      // 清空待处理状态
      clearPendingChart();
      clearPendingIndicators();
      clearPendingSupportResistance();
      clearPendingStrategy();
    });
    _scrollToBottom();

    if (chartIndex != null) {
      _loadChartAt(chartIndex!, interval: ChartInterval.d1);
    }
  }

  int _appendOrResetStreamingAssistant() {
    final idx = _streamingAssistantIndex;
    if (idx != null && idx >= 0 && idx < _feed.length) {
      final item = _feed[idx];
      if (item.kind == _FeedItemKind.assistant && item.isStreaming) {
        _feed[idx] = item.copyWith(text: '');
        return idx;
      }
    }

    _feed.add(_FeedItem.assistant('', isStreaming: true));
    return _feed.length - 1;
  }

  void _appendStreamingAssistantDelta(String delta) {
    final idx = _streamingAssistantIndex;
    if (idx == null || idx < 0 || idx >= _feed.length) {
      _streamingAssistantIndex = _appendOrResetStreamingAssistant();
      return _appendStreamingAssistantDelta(delta);
    }

    final item = _feed[idx];
    if (item.kind != _FeedItemKind.assistant) return;
    _feed[idx] = item.copyWith(text: (item.text ?? '') + delta);
  }

  void _finalizeStreamingAssistant() {
    final idx = _streamingAssistantIndex;
    if (idx == null || idx < 0 || idx >= _feed.length) return;
    final item = _feed[idx];
    if (item.kind != _FeedItemKind.assistant) return;
    _feed[idx] = item.copyWith(isStreaming: false);
    _streamingAssistantIndex = null;
  }

  void _loadChartAt(int index, {required ChartInterval interval}) {
    final item = (index >= 0 && index < _feed.length) ? _feed[index] : null;
    final symbol = item?.symbol;
    if (item == null || symbol == null || symbol.isEmpty) return;

    // mark loading
    setState(() {
      _feed[index] = item.copyWithChart(_ChartData.loading(interval: interval));
    });

    () async {
      try {
        final normalizedSymbol = normalizeSymbolForApi(symbol);
        final detail = await _stocksService.fetchStockDetail(symbol: normalizedSymbol);

        final exchange = normalizeExchange(detail.exchange, fallbackSymbol: symbol);

        final now = DateTime.now().toUtc();
        final range = _timeRange(now, interval);

        final main = await _stocksService.fetchPrices(
          exchange: exchange,
          symbol: normalizedSymbol,
          interval: range.interval,
          startIso: range.start.toIso8601String(),
          endIso: range.end.toIso8601String(),
        );

        // Start price: previous 2w daily ending at main start (iOS-aligned).
        final historyEnd = range.start;
        final historyStart = historyEnd.subtract(const Duration(days: 14));
        double? startPrice;
        try {
          final history = await _stocksService.fetchPrices(
            exchange: exchange,
            symbol: normalizedSymbol,
            interval: '1d',
            startIso: historyStart.toIso8601String(),
            endIso: historyEnd.toIso8601String(),
          );
          if (history.isNotEmpty) startPrice = history.last.close;
        } catch (_) {
          // Ignore history failures; fallback below.
        }

        if (main.isEmpty) throw StateError('No price series');
        final current = main.last.close;
        startPrice ??= main.first.close;

        final delta = current - startPrice;
        final pct = startPrice == 0 ? 0.0 : (delta / startPrice) * 100.0;

        // 对齐iOS：涨跌幅格式为"▲ +0.64%"或"▼ -0.64%"
        final arrow = delta > 0 ? '▲' : (delta < 0 ? '▼' : '');
        final sign = delta > 0 ? '+' : '';
        final changeText = '$arrow $sign${pct.toStringAsFixed(2)}%';
        final changeColor = delta > 0
            ? const Color(0xFF25A750)
            : (delta < 0 ? const Color(0xFFF53636) : const Color(0xFF8E8E93));

        final points = main.map((e) => ChartPoint(timestamp: e.timestamp, value: e.close)).toList(growable: false);
        final timezoneName = detail.exchangeTimezoneName ?? detail.timezone;

        if (!mounted) return;
        setState(() {
          final old = _feed[index];
          _feed[index] = old.copyWithChart(
            _ChartData(
              isLoading: false,
              priceText: current.toStringAsFixed(2),
              changeText: changeText,
              changeColor: changeColor,
              points: points,
              timezoneName: timezoneName,
              interval: interval,
              onIntervalChange: (newInterval) {
                _loadChartAt(index, interval: newInterval);
              },
            ),
          );
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          final old = _feed[index];
          _feed[index] = old.copyWithChart(
            _ChartData(
              isLoading: false,
              priceText: '-',
              changeText: 'Error',
              changeColor: const Color(0xFF8E8E93),
              points: null,
              timezoneName: null,
              interval: interval,
              onIntervalChange: (newInterval) {
                _loadChartAt(index, interval: newInterval);
              },
            ),
          );
        });
      }
    }();
  }

  /// 顶部导航栏
  Widget _buildNavBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 左：历史记录
          IconButton(
            onPressed: _onTapHistory,
            icon: Image.asset(
              'assets/icons/ic_history.png',
              width: 36,
              height: 36,
              color: HomeTokens.textPrimary,
            ),
          ),
          // 右：新建聊天
          IconButton(
            onPressed: _onTapNewChat,
            icon: Image.asset(
              'assets/icons/ic_newchat.png',
              width: 36,
              height: 36,
              color: HomeTokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  /// 点击历史记录
  void _onTapHistory() {
    // TODO: 跳转到聊天历史列表
    debugPrint('Tap history');
  }

  /// 点击新建聊天
  void _onTapNewChat() {
    // 停止当前流
    _stopStreaming();
    // 清空聊天记录
    setState(() {
      _feed.clear();
      _chatId = null;
      _isChatMode = false;
      _inputController.clear();
      // 使用 mixin 方法清空待处理状态
      clearPendingState();
      _pendingPlanMessages.clear();
      _currentPlanIndex = null;
      _streamingAssistantIndex = null;
      _loadingBubbleIndex = null;
      // 重新加载热门股票
      _updateDefaultSelection();
      _updateAutoPrompt();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home_bg.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Column(
              children: [
                // 顶部导航栏
                _buildNavBar(),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        // 聊天模式下隐藏标题、区域切换、热门股票
                        if (!_isChatMode) ...[
                          const SizedBox(height: HomeTokens.sectionTop),
                          Text(
                            l10n.homeTitle,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: HomeTokens.textPrimary,
                            ),
                          ),
                          const SizedBox(height: HomeTokens.sectionSpacing),
                          RegionToggle(
                            region: _region,
                            onChanged: (r) {
                              setState(() {
                                _region = r;
                                // 切换区域时更新默认选中的股票
                                _selectedHotStockCode = null;
                                _updateDefaultSelection();
                              });
                            },
                          ),
                          const SizedBox(height: HomeTokens.sectionSpacing),
                          HotStocksRow(
                            region: _region,
                            stocks: _allHotStocks,
                            isLoading: _isLoadingHotStocks,
                            selectedCode: _selectedHotStockCode,
                            onStockSelected: (code) {
                              setState(() {
                                _selectedHotStockCode = code;
                                _updateAutoPrompt();
                              });
                            },
                          ),
                          const SizedBox(height: HomeTokens.sectionSpacing),
                        ] else ...[
                          const SizedBox(height: 8),
                        ],
                        // 聊天消息列表（无初始气泡，提示直接显示在输入框）
                        if (_feed.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: HomeTokens.pageHorizontal),
                            child: Column(
                              children: [
                                for (final item in _feed) ...[
                                  item.build(context, l10n: l10n),
                                  const SizedBox(height: HomeTokens.messageSpacing),
                                ],
                              ],
                            ),
                          ),
                        // 聊天模式下隐藏偏好数据区域
                        if (!_isChatMode) ...[
                          const SizedBox(height: HomeTokens.sectionSpacing),
                          Text(
                            l10n.homeDataTitle,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: HomeTokens.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: HomeTokens.sectionSpacing),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: HomeTokens.pageHorizontal),
                            child: DataTags(
                              selectedKey: _selectedTagKey,
                              onTagSelected: (key) {
                                setState(() {
                                  _selectedTagKey = key;
                                  _updateAutoPrompt();
                                });
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
                InputBar(
                  controller: _inputController,
                  attemptsText: l10n.homeDailyAttempts('10'),
                  disclaimerText: l10n.homeDisclaimer,
                  placeholder: l10n.homeInputPlaceholder,
                  isStreaming: _isStreaming,
                  onSend: () {
                    _sendPrompt(_inputController.text);
                  },
                  onStop: _stopStreaming,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _FeedItemKind {
  user,
  assistant,
  chart,
  indicators,
  supportResistance,
  strategy,
  plan,
  loading, // 加载中占位气泡
}

class _FeedItem {
  const _FeedItem._({
    required this.kind,
    this.text,
    this.isStreaming = false,
    this.symbol,
    this.chartData,
    this.indicatorTitle,
    this.indicatorStock,
    this.indicatorTimeText,
    this.indicatorGroups,
    this.supportResistance,
    this.strategyInfo,
    this.planMessages,
  });

  factory _FeedItem.user(String text) => _FeedItem._(kind: _FeedItemKind.user, text: text);

  factory _FeedItem.loading() => const _FeedItem._(kind: _FeedItemKind.loading);

  factory _FeedItem.assistant(String text, {bool isStreaming = false}) =>
      _FeedItem._(kind: _FeedItemKind.assistant, text: text, isStreaming: isStreaming);

  factory _FeedItem.chart(String symbol, {required _ChartData data}) =>
      _FeedItem._(kind: _FeedItemKind.chart, symbol: symbol, chartData: data);

  factory _FeedItem.plan(Map<String, PlanMessageData> messages) =>
      _FeedItem._(kind: _FeedItemKind.plan, planMessages: messages);

  factory _FeedItem.indicators({
    required String stock,
    String? title,
    required String timeText,
    required List<TechnicalIndicatorGroup> groups,
  }) =>
      _FeedItem._(
        kind: _FeedItemKind.indicators,
        indicatorTitle: title,
        indicatorStock: stock,
        indicatorTimeText: timeText,
        indicatorGroups: groups,
      );

  factory _FeedItem.strategy(_StrategyInfo info) =>
      _FeedItem._(kind: _FeedItemKind.strategy, strategyInfo: info);

  factory _FeedItem.supportResistance(SupportResistanceData data) =>
      _FeedItem._(kind: _FeedItemKind.supportResistance, supportResistance: data);

  final _FeedItemKind kind;
  final String? text;
  final bool isStreaming;
  final String? symbol;
  final _ChartData? chartData;
  final String? indicatorTitle;
  final String? indicatorStock;
  final String? indicatorTimeText;
  final List<TechnicalIndicatorGroup>? indicatorGroups;
  final SupportResistanceData? supportResistance;
  final _StrategyInfo? strategyInfo;
  final Map<String, PlanMessageData>? planMessages;

  _FeedItem copyWith({String? text, bool? isStreaming}) {
    return _FeedItem._(
      kind: kind,
      text: text ?? this.text,
      isStreaming: isStreaming ?? this.isStreaming,
      symbol: symbol,
      chartData: chartData,
      indicatorTitle: indicatorTitle,
      indicatorStock: indicatorStock,
      indicatorTimeText: indicatorTimeText,
      indicatorGroups: indicatorGroups,
      supportResistance: supportResistance,
      strategyInfo: strategyInfo,
      planMessages: planMessages,
    );
  }

  _FeedItem copyWithChart(_ChartData chart) {
    return _FeedItem._(
      kind: kind,
      text: text,
      isStreaming: isStreaming,
      symbol: symbol,
      chartData: chart,
      indicatorTitle: indicatorTitle,
      indicatorStock: indicatorStock,
      indicatorTimeText: indicatorTimeText,
      indicatorGroups: indicatorGroups,
      supportResistance: supportResistance,
      strategyInfo: strategyInfo,
      planMessages: planMessages,
    );
  }

  Widget build(BuildContext context, {required AppLocalizations l10n}) {
    switch (kind) {
      case _FeedItemKind.user:
        return ChatBubble.user(text: text ?? '');
      case _FeedItemKind.assistant:
        return ChatBubble.assistant(text: (text ?? '').isEmpty && isStreaming ? '...' : (text ?? ''));
      case _FeedItemKind.chart:
        final data = chartData ?? const _ChartData.loading();
        final chartTitle = (symbol != null && symbol!.isNotEmpty)
            ? l10n.chartRecentPriceTitle(symbol!)
            : '';
        return ChartCard(
          title: chartTitle,
          priceText: data.priceText,
          changeText: data.changeText,
          changeColor: data.changeColor,
          points: data.points,
          isLoading: data.isLoading,
          onIntervalChange: data.onIntervalChange,
          initialInterval: data.interval,
          timezoneName: data.timezoneName,
        );
      case _FeedItemKind.indicators:
        final stock = indicatorStock ?? '';
        final title = (indicatorTitle != null && indicatorTitle!.trim().isNotEmpty)
            ? indicatorTitle!
            : (stock.isNotEmpty ? l10n.technicalIndicatorTitle(stock) : l10n.homeDataTitle);
        return TechnicalIndicatorCard(
          title: title,
          timeText: indicatorTimeText ?? '',
          groups: indicatorGroups ?? const [],
        );

      case _FeedItemKind.supportResistance:
        final data = supportResistance;
        if (data == null) {
          return const SizedBox.shrink();
        }
        return SupportResistanceCard(data: data);

      case _FeedItemKind.strategy:
        final info = strategyInfo;
        if (info == null) return const SizedBox.shrink();

        final header = info.headerStock;
        final sym = header?.symbol ?? '';
        final qty = header?.quantityInt ?? 0;
        final conditions = info.conditionsWithAction;
        return StrategyCard(
          quantity: qty,
          symbol: sym,
          conditionsWithAction: conditions,
          footerText: l10n.strategyCardFooter,
          onLiveTrade: null,
          onPaperTrade: () {},
          onQuickTest: () {},
          onEdit: () {},
        );

      case _FeedItemKind.plan:
        final messages = planMessages;
        if (messages == null || messages.isEmpty) {
          return const SizedBox.shrink();
        }
        return _PlanBubble(messages: messages);

      case _FeedItemKind.loading:
        return const _LoadingBubble();
    }
  }
}

/// Plan气泡视图 - 显示所有计划消息
class _PlanBubble extends StatelessWidget {
  const _PlanBubble({required this.messages});

  final Map<String, PlanMessageData> messages;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        decoration: BoxDecoration(
          color: HomeTokens.assistantBubbleBg,
          borderRadius: BorderRadius.circular(HomeTokens.bubbleRadius),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in messages.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      entry.isCompleted
                          ? Icons.check_circle
                          : Icons.access_time,
                      color: entry.isCompleted
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFFF9800),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.message,
                        style: const TextStyle(
                          fontSize: 16,
                          color: HomeTokens.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Loading气泡视图 - 显示 1-3 个点的循环动效（对齐 iOS LoadingBubbleView）
class _LoadingBubble extends StatefulWidget {
  const _LoadingBubble();

  @override
  State<_LoadingBubble> createState() => _LoadingBubbleState();
}

class _LoadingBubbleState extends State<_LoadingBubble> {
  Timer? _timer;
  int _dotCount = 1; // 1, 2, 3 循环

  @override
  void initState() {
    super.initState();
    _startAnimating();
  }

  @override
  void dispose() {
    _stopAnimating();
    super.dispose();
  }

  void _startAnimating() {
    // 对齐 iOS: 每 0.4 秒切换
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (mounted) {
        setState(() {
          // 1 -> 2 -> 3 -> 1 循环
          _dotCount = (_dotCount % 3) + 1;
        });
      }
    });
  }

  void _stopAnimating() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        decoration: BoxDecoration(
          color: HomeTokens.assistantBubbleBg,
          borderRadius: BorderRadius.circular(HomeTokens.bubbleRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        constraints: const BoxConstraints(minWidth: 50),
        child: Text(
          '.' * _dotCount,
          style: const TextStyle(
            fontSize: 16,
            color: HomeTokens.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _ChartData {
  const _ChartData({
    required this.isLoading,
    required this.priceText,
    required this.changeText,
    required this.changeColor,
    required this.points,
    required this.timezoneName,
    required this.interval,
    required this.onIntervalChange,
  });

  const _ChartData.loading({this.interval = ChartInterval.d1})
      : isLoading = true,
        priceText = '-',
        changeText = '--',
        changeColor = const Color(0xFF8E8E93),
        points = null,
        timezoneName = null,
        onIntervalChange = null;

  final bool isLoading;
  final String priceText;
  final String changeText;
  final Color changeColor;
  final List<ChartPoint>? points;
  final String? timezoneName;
  final ChartInterval interval;
  final ValueChanged<ChartInterval>? onIntervalChange;
}

class _ChartTimeRange {
  const _ChartTimeRange({required this.start, required this.end, required this.interval});

  final DateTime start;
  final DateTime end;
  final String interval;
}

_ChartTimeRange _timeRange(DateTime nowUtc, ChartInterval interval) {
  return switch (interval) {
    ChartInterval.d1 => _ChartTimeRange(
        start: nowUtc.subtract(const Duration(days: 1)),
        end: nowUtc,
        interval: '1m',
      ),
    ChartInterval.w1 => _ChartTimeRange(
        start: nowUtc.subtract(const Duration(days: 7)),
        end: nowUtc,
        interval: '1m',
      ),
    ChartInterval.m1 => _ChartTimeRange(
        start: nowUtc.subtract(const Duration(days: 30)),
        end: nowUtc,
        interval: '1d',
      ),
    ChartInterval.m3 => _ChartTimeRange(
        start: nowUtc.subtract(const Duration(days: 90)),
        end: nowUtc,
        interval: '1d',
      ),
    ChartInterval.m6 => _ChartTimeRange(
        start: nowUtc.subtract(const Duration(days: 180)),
        end: nowUtc,
        interval: '1d',
      ),
  };
}

class _StrategyInfo {
  const _StrategyInfo({
    required this.strategyId,
    required this.name,
    required this.items,
  });

  factory _StrategyInfo.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['strategylets'] is List)
        ? (json['strategylets'] as List)
        : (json['components'] is List)
            ? (json['components'] as List)
            : const [];

    final items = <_Strategylet>[];
    for (final e in rawItems) {
      if (e is Map<String, dynamic>) {
        items.add(_Strategylet.fromJson(e));
      } else if (e is Map) {
        items.add(_Strategylet.fromJson(e.cast<String, dynamic>()));
      }
    }

    return _StrategyInfo(
      strategyId: json['strategy_id']?.toString() ?? json['strategyId']?.toString(),
      name: json['name']?.toString(),
      items: items,
    );
  }

  final String? strategyId;
  final String? name;
  final List<_Strategylet> items;

  _StrategyStock? get headerStock {
    for (final it in items) {
      final s = it.action?.stocks.firstOrNull;
      if (s != null && (s.symbol ?? '').trim().isNotEmpty) return s;
    }
    return null;
  }

  List<String> get conditionLines {
    final lines = <String>[];
    for (final it in items) {
      final nl = (it.conditionsNaturalLanguage ?? '').trim();
      if (nl.isNotEmpty) {
        lines.addAll(nl.split(RegExp(r'\r?\n')).map((e) => e.trim()).where((e) => e.isNotEmpty));
        continue;
      }

      // Fallback: render structured conditions if present.
      for (final c in it.conditions) {
        final rendered = c.renderedText;
        if (rendered.isNotEmpty) lines.add(rendered);
      }
    }

    return lines.where((e) => e.trim().isNotEmpty).toList(growable: false);
  }

  /// 返回条件列表，每个条件包含类型（buy/sell）
  List<StrategyConditionData> get conditionsWithAction {
    final result = <StrategyConditionData>[];
    for (final it in items) {
      final action = it.action;
      final nl = (it.conditionsNaturalLanguage ?? '').trim();
      if (nl.isNotEmpty) {
        result.add(StrategyConditionData(
          text: nl,
          actionKey: action?.key,
          actionLabel: action?.label,
        ));
      } else {
        // Fallback: render structured conditions if present.
        for (final c in it.conditions) {
          final rendered = c.renderedText;
          if (rendered.isNotEmpty) {
            result.add(StrategyConditionData(
              text: rendered,
              actionKey: action?.key,
              actionLabel: action?.label,
            ));
          }
        }
      }
    }
    return result;
  }
}

class _Strategylet {
  const _Strategylet({
    required this.conditionsNaturalLanguage,
    required this.conditions,
    required this.action,
  });

  factory _Strategylet.fromJson(Map<String, dynamic> json) {
    final rawConditions = (json['conditions'] is List) ? (json['conditions'] as List) : const [];
    final conditions = <_StrategyCondition>[];
    for (final e in rawConditions) {
      if (e is Map<String, dynamic>) {
        conditions.add(_StrategyCondition.fromJson(e));
      } else if (e is Map) {
        conditions.add(_StrategyCondition.fromJson(e.cast<String, dynamic>()));
      }
    }

    final actionJson = json['action'];
    _StrategyAction? action;
    if (actionJson is Map<String, dynamic>) {
      action = _StrategyAction.fromJson(actionJson);
    } else if (actionJson is Map) {
      action = _StrategyAction.fromJson(actionJson.cast<String, dynamic>());
    }

    return _Strategylet(
      conditionsNaturalLanguage: json['conditions_natural_language']?.toString(),
      conditions: conditions,
      action: action,
    );
  }

  final String? conditionsNaturalLanguage;
  final List<_StrategyCondition> conditions;
  final _StrategyAction? action;
}

class _StrategyAction {
  const _StrategyAction({
    required this.key,
    required this.label,
    required this.stocks,
  });

  factory _StrategyAction.fromJson(Map<String, dynamic> json) {
    final raw = (json['stocks'] is List) ? (json['stocks'] as List) : const [];
    final stocks = <_StrategyStock>[];
    for (final e in raw) {
      if (e is Map<String, dynamic>) {
        stocks.add(_StrategyStock.fromJson(e));
      } else if (e is Map) {
        stocks.add(_StrategyStock.fromJson(e.cast<String, dynamic>()));
      }
    }
    return _StrategyAction(
      key: json['key']?.toString(),
      label: json['label']?.toString(),
      stocks: stocks,
    );
  }

  final String? key;
  final String? label;
  final List<_StrategyStock> stocks;

  /// 是否是买入
  bool get isBuy => (key ?? '').toLowerCase() == 'buy';
  /// 是否是卖出
  bool get isSell => (key ?? '').toLowerCase() == 'sell';
}

class _StrategyStock {
  const _StrategyStock({
    required this.symbol,
    required this.quantity,
    required this.region,
  });

  factory _StrategyStock.fromJson(Map<String, dynamic> json) {
    return _StrategyStock(
      symbol: json['symbol']?.toString(),
      quantity: toDouble(json['quantity']),
      region: json['region']?.toString(),
    );
  }

  final String? symbol;
  final double? quantity;
  final String? region;

  int get quantityInt => (quantity ?? 0).toInt();
}

class _StrategyCondition {
  const _StrategyCondition({
    required this.targetLabel,
    required this.sourceLabel,
    required this.operatorLabel,
  });

  factory _StrategyCondition.fromJson(Map<String, dynamic> json) {
    String? labelFromWrapper(Object? wrapper) {
      if (wrapper is Map) {
        final indicator = wrapper['indicator'];
        if (indicator is Map) {
          final label = indicator['label']?.toString();
          if (label != null && label.trim().isNotEmpty) return label;
        }
      }
      return null;
    }

    final operatorJson = json['operator'];
    String? opLabel;
    if (operatorJson is Map) {
      opLabel = operatorJson['label']?.toString() ?? operatorJson['key']?.toString();
    }

    return _StrategyCondition(
      targetLabel: labelFromWrapper(json['target']),
      sourceLabel: labelFromWrapper(json['source']),
      operatorLabel: opLabel,
    );
  }

  final String? targetLabel;
  final String? sourceLabel;
  final String? operatorLabel;

  String get renderedText {
    final t = (targetLabel ?? '').trim();
    final s = (sourceLabel ?? '').trim();
    final op = (operatorLabel ?? '').trim();
    final parts = [t, op, s].where((e) => e.isNotEmpty).toList(growable: false);
    return parts.join(' ');
  }
}

extension ListFirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
