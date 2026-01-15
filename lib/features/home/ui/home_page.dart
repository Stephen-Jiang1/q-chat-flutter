import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../chat/chat_service.dart';
import '../chat/sse_event.dart';
import '../chat/sse_stream.dart';
import '../services/stocks_service.dart';

import 'home_tokens.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chart_card.dart';
import 'widgets/strategy_card.dart';
import 'widgets/technical_indicator_card.dart';
import 'widgets/support_resistance_card.dart';

enum HomeRegion { hk, us }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HomeRegion _region = HomeRegion.hk;

  final _inputController = TextEditingController();

  final ChatService _chatService = ChatService();
  String? _chatId;
  SSEStreamHandle? _stream;
  final Set<String> _processedEventIds = <String>{};

  final List<_FeedItem> _feed = <_FeedItem>[];
  int? _streamingAssistantIndex;

  final StocksService _stocksService = StocksService();

  String? _pendingChartSymbol;
  final Set<String> _pendingIndicatorKeys = <String>{};
  final Map<String, List<TechnicalIndicatorItem>> _pendingIndicatorGroups = <String, List<TechnicalIndicatorItem>>{};
  String? _pendingIndicatorStock;
  String? _pendingIndicatorDatetime;
  String? _pendingIndicatorTickInterval;
  String? _pendingIndicatorTitle;
  final Map<String, SupportResistanceData> _pendingSupportResistance = <String, SupportResistanceData>{};
  _StrategyInfo? _pendingStrategyInfo;
  String? _pendingPlanText;

  @override
  void dispose() {
    _stream?.cancel();
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;

    FocusScope.of(context).unfocus();
    _inputController.clear();

    _stream?.cancel();
    _stream = null;
    _processedEventIds.clear();
    _pendingChartSymbol = null;
    _pendingIndicatorKeys.clear();
    _pendingIndicatorGroups.clear();
    _pendingIndicatorStock = null;
    _pendingIndicatorDatetime = null;
    _pendingIndicatorTickInterval = null;
    _pendingIndicatorTitle = null;
    _pendingSupportResistance.clear();
    _pendingStrategyInfo = null;
    _pendingPlanText = null;

    setState(() {
      _feed.add(_FeedItem.user(trimmed));
      _streamingAssistantIndex = _appendOrResetStreamingAssistant();
    });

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
      setState(() {
        _appendAssistantText('Error: $e');
        _finalizeStreamingAssistant();
      });
    }
  }

  void _handleSseEvent(SSEEvent event) {
    final id = event.id;
    if (id != null && id.isNotEmpty) {
      if (_processedEventIds.contains(id)) return;
      _processedEventIds.add(id);
    }

    switch (event.type) {
      case 'message_start':
        setState(() {
          _streamingAssistantIndex = _appendOrResetStreamingAssistant();
        });
        return;

      case 'message':
        final delta = ChatService.parseChunk(event.data);
        if (delta == null || delta.isEmpty) return;
        setState(() {
          _appendStreamingAssistantDelta(delta);
        });
        return;

      case 'plan':
        // Keep a simple snapshot for now; iOS shows a dedicated plan bubble.
        _pendingPlanText = ChatService.parseChunk(event.data) ?? _pendingPlanText;
        return;

      case 'task_complete':
        final t = ChatService.parseChunk(event.data);
        if (t == null || t.isEmpty) return;
        setState(() {
          _appendAssistantText(t);
        });
        return;

      case 'price_chart':
        _pendingChartSymbol = _extractSymbolFromJson(event.data) ?? _pendingChartSymbol;
        return;

      case 'technical_indicator':
        final indicator = _parseTechnicalIndicator(event.data);
        if (indicator == null) return;
        if (_pendingIndicatorKeys.contains(indicator.key)) return;
        _pendingIndicatorKeys.add(indicator.key);

        final groupTitle = indicator.groupLabel;
        final items = _pendingIndicatorGroups.putIfAbsent(groupTitle, () => <TechnicalIndicatorItem>[]);
        items.add(
          TechnicalIndicatorItem(
            label: indicator.shortLabel,
            valueText: _formatIndicatorValue(indicator.value),
          ),
        );

        _pendingIndicatorStock = indicator.stock;
        _pendingIndicatorDatetime = indicator.datetime;
        _pendingIndicatorTickInterval = indicator.tickInterval;
        if (indicator.title.trim().isNotEmpty) {
          _pendingIndicatorTitle = indicator.title;
        }
        return;

      case 'support_and_resistance_level':
        final sr = _parseSupportResistance(event.data);
        if (sr == null) return;

        final existing = _pendingSupportResistance[sr.stock];
        if (existing == null || existing.datetime != sr.datetime) {
          _pendingSupportResistance[sr.stock] = sr;
        } else {
          _pendingSupportResistance[sr.stock] = _mergeSupportResistance(existing, sr);
        }
        return;

      case 'strategy_info':
      case 'strategy_info_block':
        final map = _decodeJsonMap(event.data);
        if (map == null) return;
        _pendingStrategyInfo = _StrategyInfo.fromJson(map);
        return;

      case 'error':
        final msg = ChatService.parseChunk(event.data) ?? 'Unknown error';
        setState(() {
          _appendAssistantText('Error: $msg');
          _finalizeStreamingAssistant();
        });
        return;

      case 'complete':
        int? chartIndex;
        final indicatorGroupsSnapshot = _pendingIndicatorGroups.entries
            .map(
              (e) => TechnicalIndicatorGroup(
                title: e.key,
                items: e.value,
              ),
            )
            .toList(growable: false)
          ..sort((a, b) => a.title.compareTo(b.title));

        final indicatorStockSnapshot = _pendingIndicatorStock ?? '';
        final indicatorTitleSnapshot = _pendingIndicatorTitle;
        final dt = _pendingIndicatorDatetime;
        final tick = _pendingIndicatorTickInterval;
        final indicatorTimeTextSnapshot = (dt != null && dt.isNotEmpty && tick != null && tick.isNotEmpty)
            ? '$dt ($tick)'
            : (dt ?? '');
        setState(() {
          _finalizeStreamingAssistant();

          if ((_pendingPlanText ?? '').trim().isNotEmpty) {
            _appendAssistantText(_pendingPlanText!.trim());
          }

          if (_pendingChartSymbol != null) {
            chartIndex = _feed.length;
            _feed.add(_FeedItem.chart(_pendingChartSymbol!, data: const _ChartData.loading()));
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

          if (_pendingSupportResistance.isNotEmpty) {
            for (final data in _pendingSupportResistance.values) {
              _feed.add(_FeedItem.supportResistance(data));
            }
          }

          if (_pendingStrategyInfo != null) {
            _feed.add(_FeedItem.strategy(_pendingStrategyInfo!));
          }

          _pendingChartSymbol = null;
          _pendingIndicatorKeys.clear();
          _pendingIndicatorGroups.clear();
          _pendingIndicatorStock = null;
          _pendingIndicatorDatetime = null;
          _pendingIndicatorTickInterval = null;
          _pendingIndicatorTitle = null;
          _pendingSupportResistance.clear();
          _pendingStrategyInfo = null;
          _pendingPlanText = null;
        });

        if (chartIndex != null) {
          _loadChartAt(chartIndex!, interval: ChartInterval.d1);
        }
        return;

      default:
        return;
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

  void _appendAssistantText(String text) {
    _feed.add(_FeedItem.assistant(text));
  }

  void _loadChartAt(int index, {required ChartInterval interval}) {
    final item = (index >= 0 && index < _feed.length) ? _feed[index] : null;
    final symbol = item?.symbol;
    if (item == null || symbol == null || symbol.isEmpty) return;

    // mark loading
    setState(() {
      _feed[index] = item.copyWithChart(const _ChartData.loading());
    });

    () async {
      try {
        final normalizedSymbol = _normalizeSymbolForApi(symbol);
        final detail = await _stocksService.fetchStockDetail(symbol: normalizedSymbol);

        final exchange = _normalizeExchange(detail.exchange, fallbackSymbol: symbol);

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

        final sign = delta > 0 ? '+' : (delta < 0 ? '-' : '');
        final absDelta = delta.abs();
        final absPct = pct.abs();
        final changeText = '$sign${absPct.toStringAsFixed(2)}% ($sign${absDelta.toStringAsFixed(2)})';
        final changeColor = delta > 0
            ? const Color(0xFF25A750)
            : (delta < 0 ? const Color(0xFFF53636) : const Color(0xFF8E8E93));

        final values = main.map((e) => e.close).toList(growable: false);

        if (!mounted) return;
        setState(() {
          final old = _feed[index];
          _feed[index] = old.copyWithChart(
            _ChartData(
              isLoading: false,
              priceText: current.toStringAsFixed(2),
              changeText: changeText,
              changeColor: changeColor,
              values: values,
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
              values: null,
              onIntervalChange: (newInterval) {
                _loadChartAt(index, interval: newInterval);
              },
            ),
          );
        });
      }
    }();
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
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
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
                        _RegionToggle(
                          region: _region,
                          onChanged: (r) {
                            setState(() {
                              _region = r;
                            });
                          },
                        ),
                        const SizedBox(height: HomeTokens.sectionSpacing),
                        _HotStocksRow(region: _region),
                        const SizedBox(height: HomeTokens.sectionSpacing),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: HomeTokens.pageHorizontal),
                          child: Column(
                            children: [
                              if (_feed.isEmpty)
                                const ChatBubble.assistant(
                                  text: 'Ask me about a stock, e.g. “Analyse 9988”.',
                                ),

                              for (final item in _feed) ...[
                                item.build(context, l10n: l10n),
                                const SizedBox(height: HomeTokens.messageSpacing),
                              ],
                            ],
                          ),
                        ),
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
                          child: _DataTags(),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
                _InputBar(
                  controller: _inputController,
                  attemptsText: l10n.homeDailyAttempts('10'),
                  disclaimerText: l10n.homeDisclaimer,
                  placeholder: l10n.homeInputPlaceholder,
                  onSend: () {
                    _sendPrompt(_inputController.text);
                  },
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
  });

  factory _FeedItem.user(String text) => _FeedItem._(kind: _FeedItemKind.user, text: text);

  factory _FeedItem.assistant(String text, {bool isStreaming = false}) =>
      _FeedItem._(kind: _FeedItemKind.assistant, text: text, isStreaming: isStreaming);

  factory _FeedItem.chart(String symbol, {required _ChartData data}) =>
      _FeedItem._(kind: _FeedItemKind.chart, symbol: symbol, chartData: data);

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
        return ChartCard(
          title: symbol ?? '',
          priceText: data.priceText,
          changeText: data.changeText,
          changeColor: data.changeColor,
          values: data.values,
          isLoading: data.isLoading,
          onIntervalChange: data.onIntervalChange,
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
        final conditions = info.conditionLines;
        return StrategyCard(
          quantity: qty,
          symbol: sym,
          conditions: conditions,
          footerText: l10n.strategyCardFooter,
          onLiveTrade: null,
          onPaperTrade: () {},
          onQuickTest: () {},
          onEdit: () {},
        );
    }
  }
}

class _ChartData {
  const _ChartData({
    required this.isLoading,
    required this.priceText,
    required this.changeText,
    required this.changeColor,
    required this.values,
    required this.onIntervalChange,
  });

  const _ChartData.loading()
      : isLoading = true,
        priceText = '-',
        changeText = '--',
        changeColor = const Color(0xFF8E8E93),
        values = null,
        onIntervalChange = null;

  final bool isLoading;
  final String priceText;
  final String changeText;
  final Color changeColor;
  final List<double>? values;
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

String _normalizeSymbolForApi(String symbol) {
  final s = symbol.trim();
  if (s.toLowerCase().endsWith('.hk')) return s.substring(0, s.length - 3);
  if (s.toLowerCase().endsWith('.ss')) return s.substring(0, s.length - 3);
  return s;
}

String _normalizeExchange(String? exchange, {required String fallbackSymbol}) {
  final ex = (exchange ?? '').toUpperCase();
  if (ex == 'NMS' || ex == 'NYSE' || ex == 'NASDAQ' || ex == 'AMEX') return 'US';

  if (ex.isNotEmpty) return ex;

  // Fallback: numeric codes are HK by convention.
  final trimmed = fallbackSymbol.trim();
  final isAllDigits = RegExp(r'^\d+$').hasMatch(trimmed);
  return isAllDigits ? 'HK' : 'US';
}

String? _extractSymbolFromJson(Uint8List data) {
  final map = _decodeJsonMap(data);
  if (map == null) return null;
  final v = map['stock'] ?? map['symbol'] ?? map['ticker'];
  final s = v?.toString().trim();
  if (s == null || s.isEmpty) return null;
  return s;
}

Map<String, dynamic>? _decodeJsonMap(Uint8List data) {
  try {
    final text = utf8.decode(data, allowMalformed: true);
    final obj = jsonDecode(text);
    if (obj is Map<String, dynamic>) return obj;
  } catch (_) {}
  return null;
}

class _TechnicalIndicator {
  const _TechnicalIndicator({
    required this.key,
    required this.groupLabel,
    required this.shortLabel,
    required this.value,
    required this.tickInterval,
    required this.datetime,
    required this.stock,
    required this.title,
  });

  final String key;
  final String groupLabel;
  final String shortLabel;
  final double value;
  final String tickInterval;
  final String datetime;
  final String stock;
  final String title;
}

_TechnicalIndicator? _parseTechnicalIndicator(Uint8List data) {
  final map = _decodeJsonMap(data);
  if (map == null) return null;

  final key = map['key']?.toString();
  final groupLabel = map['group_label']?.toString();
  final shortLabel = map['short_label']?.toString();
  final tickInterval = map['tick_interval']?.toString();
  final datetime = map['datetime']?.toString();
  final stock = map['stock']?.toString();
  final title = map['title']?.toString();

  final value = _toDouble(map['value']);
  if (key == null || key.isEmpty) return null;
  if (groupLabel == null || groupLabel.isEmpty) return null;
  if (shortLabel == null || shortLabel.isEmpty) return null;
  if (tickInterval == null || tickInterval.isEmpty) return null;
  if (datetime == null || datetime.isEmpty) return null;
  if (stock == null || stock.isEmpty) return null;
  if (title == null || title.isEmpty) return null;
  if (value == null) return null;

  return _TechnicalIndicator(
    key: key,
    groupLabel: groupLabel,
    shortLabel: shortLabel,
    value: value,
    tickInterval: tickInterval,
    datetime: datetime,
    stock: stock,
    title: title,
  );
}

String _formatIndicatorValue(double v) {
  // Keep compact like iOS labels: trim trailing zeros.
  final fixed = v.toStringAsFixed(4);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

double? _toDouble(Object? v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

int? _toInt(Object? v) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt();
  return null;
}

SupportResistanceData? _parseSupportResistance(Uint8List data) {
  final map = _decodeJsonMap(data);
  if (map == null) return null;

  final stock = map['stock']?.toString();
  final datetime = map['datetime']?.toString();
  final key = map['key']?.toString();
  final definition = map['definition']?.toString() ?? '';

  final value = _toDouble(map['value']);

  final params = map['params'];
  int? level;
  if (params is Map) {
    level = _toInt(params['level']);
  }

  if (stock == null || stock.isEmpty) return null;
  if (datetime == null || datetime.isEmpty) return null;
  if (key == null || key.isEmpty) return null;
  if (value == null) return null;
  if (level == null) return null;

  final lvl = SupportResistanceLevel(level: level, value: value);
  if (key == 'support_level') {
    return SupportResistanceData(
      stock: stock,
      datetime: datetime,
      definition: definition,
      supportLevels: [lvl],
      resistanceLevels: const [],
    );
  }
  return SupportResistanceData(
    stock: stock,
    datetime: datetime,
    definition: definition,
    supportLevels: const [],
    resistanceLevels: [lvl],
  );
}

SupportResistanceData _mergeSupportResistance(SupportResistanceData a, SupportResistanceData b) {
  // Same stock+datetime; merge levels with de-dup by level index.
  final supportByLevel = <int, SupportResistanceLevel>{
    for (final l in a.supportLevels) l.level: l,
  };
  final resistanceByLevel = <int, SupportResistanceLevel>{
    for (final l in a.resistanceLevels) l.level: l,
  };

  for (final l in b.supportLevels) {
    supportByLevel.putIfAbsent(l.level, () => l);
  }
  for (final l in b.resistanceLevels) {
    resistanceByLevel.putIfAbsent(l.level, () => l);
  }

  final def = b.definition.trim().isNotEmpty ? b.definition : a.definition;

  return a.copyWith(
    definition: def,
    supportLevels: supportByLevel.values.toList(growable: false),
    resistanceLevels: resistanceByLevel.values.toList(growable: false),
  );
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
  const _StrategyAction({required this.stocks});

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
    return _StrategyAction(stocks: stocks);
  }

  final List<_StrategyStock> stocks;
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
      quantity: _toDouble(json['quantity']),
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

class _RegionToggle extends StatelessWidget {
  const _RegionToggle({
    required this.region,
    required this.onChanged,
  });

  final HomeRegion region;
  final ValueChanged<HomeRegion> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: HomeTokens.regionWidth,
      height: HomeTokens.regionHeight,
      decoration: BoxDecoration(
        color: HomeTokens.regionBg,
        borderRadius: BorderRadius.circular(HomeTokens.regionRadius),
      ),
      child: Row(
        children: [
          Expanded(
            child: _RegionButton(
              title: l10n.homeRegionHk,
              asset: 'assets/images/ic_hk.png',
              selected: region == HomeRegion.hk,
              onTap: () => onChanged(HomeRegion.hk),
            ),
          ),
          Expanded(
            child: _RegionButton(
              title: l10n.homeRegionUs,
              asset: 'assets/images/ic_us.png',
              selected: region == HomeRegion.us,
              onTap: () => onChanged(HomeRegion.us),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionButton extends StatelessWidget {
  const _RegionButton({
    required this.title,
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? HomeTokens.accent : Colors.transparent,
      borderRadius: BorderRadius.circular(HomeTokens.regionRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(HomeTokens.regionRadius),
        onTap: onTap,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(asset, width: 18, height: 18),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : HomeTokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HotStocksRow extends StatelessWidget {
  const _HotStocksRow({required this.region});

  final HomeRegion region;

  @override
  Widget build(BuildContext context) {
    final items = region == HomeRegion.hk
        ? const ['9988', '700', '3690', '1810', '1024']
        : const ['AAPL', 'TSLA', 'NVDA', 'MSFT', 'META'];

    return SizedBox(
      height: HomeTokens.hotStockHeight,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: HomeTokens.pageHorizontal),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: HomeTokens.hotStockSpacing),
        itemBuilder: (context, index) {
          return _HotStockChip(code: items[index]);
        },
      ),
    );
  }
}

class _HotStockChip extends StatelessWidget {
  const _HotStockChip({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: HomeTokens.hotStockHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: HomeTokens.hotStockBg,
        borderRadius: BorderRadius.circular(HomeTokens.hotStockRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: HomeTokens.hotStockIconSize,
            height: HomeTokens.hotStockIconSize,
            decoration: const BoxDecoration(
              color: Color.fromRGBO(255, 255, 255, 0.10),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            code,
            style: const TextStyle(
              fontSize: 14,
              color: HomeTokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DataTags extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _TagRow(tags: ['RSI', 'MACD', 'Bollinger Bands']),
        SizedBox(height: 16),
        _TagRow(tags: ['Support/Resistance', 'Trend', 'Volume']),
      ],
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final t in tags) ...[
          Expanded(
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: HomeTokens.buttonUnselectedBg,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                t,
                style: const TextStyle(
                  fontSize: 14,
                  color: HomeTokens.textPrimary,
                ),
              ),
            ),
          ),
          if (t != tags.last) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.attemptsText,
    required this.disclaimerText,
    required this.placeholder,
    required this.onSend,
  });

  final TextEditingController controller;
  final String attemptsText;
  final String disclaimerText;
  final String placeholder;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                attemptsText,
                style: const TextStyle(
                  fontSize: 11,
                  color: HomeTokens.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: HomeTokens.inputHeight,
              decoration: BoxDecoration(
                color: HomeTokens.inputCardBg,
                borderRadius: BorderRadius.circular(HomeTokens.inputRadius),
                border: Border.all(color: HomeTokens.inputBorder, width: HomeTokens.inputBorderWidth),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(HomeTokens.inputRadius),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('assets/images/home_textview_bg.png', fit: BoxFit.cover),
                    Padding(
                      padding: const EdgeInsets.only(top: 16, left: 20, right: 16, bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              maxLines: null,
                              minLines: 1,
                              style: const TextStyle(
                                fontSize: 16,
                                color: HomeTokens.textPrimary,
                                height: 1.25,
                              ),
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: placeholder,
                                hintStyle: const TextStyle(
                                  fontSize: 16,
                                  color: HomeTokens.textTertiary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: onSend,
                            child: SizedBox(
                              width: HomeTokens.inputSendW,
                              height: HomeTokens.inputSendH,
                              child: Image.asset(
                                'assets/images/home_send_btn.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                disclaimerText,
                style: const TextStyle(
                  fontSize: 9,
                  color: Color.fromRGBO(255, 255, 255, 0.70),
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
