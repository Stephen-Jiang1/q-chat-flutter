import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../chat/chat_service.dart';
import '../../chat/sse_event.dart';
import '../widgets/support_resistance_card.dart';
import '../widgets/technical_indicator_card.dart';

/// SSE 事件处理 Mixin
/// 
/// 提供 SSE 事件的解析和处理逻辑，包括：
/// - 消息事件 (message_start, message, message_end)
/// - 计划事件 (plan, task_complete)
/// - 图表事件 (price_chart)
/// - 技术指标事件 (technical_indicator)
/// - 支撑阻力事件 (support_and_resistance_level)
/// - 策略事件 (strategy_info, strategy_info_block)
mixin SSEEventHandlerMixin<T extends StatefulWidget> on State<T> {
  /// 已处理的事件 ID 集合（用于去重）
  final Set<String> processedEventIds = <String>{};

  /// 待处理的图表股票代码
  String? pendingChartSymbol;

  /// 技术指标相关状态
  final Set<String> pendingIndicatorKeys = <String>{};
  final Map<String, List<TechnicalIndicatorItem>> pendingIndicatorGroups = {};
  String? pendingIndicatorStock;
  String? pendingIndicatorDatetime;
  String? pendingIndicatorTickInterval;
  String? pendingIndicatorTitle;

  /// 支撑阻力数据
  final Map<String, SupportResistanceData> pendingSupportResistance = {};

  /// 待处理的策略信息 JSON
  Map<String, dynamic>? pendingStrategyJson;

  /// 清空所有待处理状态
  void clearPendingState() {
    processedEventIds.clear();
    pendingChartSymbol = null;
    pendingIndicatorKeys.clear();
    pendingIndicatorGroups.clear();
    pendingIndicatorStock = null;
    pendingIndicatorDatetime = null;
    pendingIndicatorTickInterval = null;
    pendingIndicatorTitle = null;
    pendingSupportResistance.clear();
    pendingStrategyJson = null;
  }

  /// 检查事件是否已处理（去重）
  bool isEventProcessed(SSEEvent event) {
    // Prefer explicit event id when available
    var id = event.id;
    // If no id provided by server, derive a stable fingerprint from type+data
    if (id == null || id.isEmpty) {
      try {
        final payload = '${event.type}:' + base64Encode(event.data);
        id = payload;
      } catch (_) {
        // If encoding fails, treat as not processed to avoid false positives
        return false;
      }
    }

    if (processedEventIds.contains(id)) return true;
    processedEventIds.add(id);
    return false;
  }

  /// 解析消息内容
  String? parseMessageDelta(SSEEvent event) {
    return ChatService.parseChunk(event.data);
  }

  /// 解析 Plan 数据
  Map<String, PlanMessageData>? parsePlanData(SSEEvent event) {
    final map = decodeJsonMap(event.data);
    if (map == null) return null;

    final result = <String, PlanMessageData>{};
    for (final entry in map.entries) {
      final taskId = entry.key;
      final value = entry.value;
      if (value is Map<String, dynamic>) {
        final message = value['message'] as String?;
        if (message != null && message.isNotEmpty) {
          result[taskId] = PlanMessageData(
            taskId: taskId,
            message: message,
            isCompleted: false,
          );
        }
      }
    }
    return result.isEmpty ? null : result;
  }

  /// 解析 task_complete 数据
  String? parseTaskCompleteId(SSEEvent event) {
    final map = decodeJsonMap(event.data);
    return map?['task_id'] as String?;
  }

  /// 处理 price_chart 事件
  void handlePriceChartEvent(SSEEvent event) {
    pendingChartSymbol = extractSymbolFromJson(event.data) ?? pendingChartSymbol;
  }

  /// 处理 technical_indicator 事件
  void handleTechnicalIndicatorEvent(SSEEvent event) {
    final indicator = parseTechnicalIndicator(event.data);
    if (indicator == null) return;
    if (pendingIndicatorKeys.contains(indicator.key)) return;
    pendingIndicatorKeys.add(indicator.key);

    final groupTitle = indicator.groupLabel;
    final items = pendingIndicatorGroups.putIfAbsent(groupTitle, () => <TechnicalIndicatorItem>[]);
    items.add(
      TechnicalIndicatorItem(
        label: indicator.shortLabel,
        valueText: formatIndicatorValue(indicator.value),
      ),
    );

    pendingIndicatorStock = indicator.stock;
    pendingIndicatorDatetime = indicator.datetime;
    pendingIndicatorTickInterval = indicator.tickInterval;
    if (indicator.title.trim().isNotEmpty) {
      pendingIndicatorTitle = indicator.title;
    }
  }

  /// 处理 support_and_resistance_level 事件
  void handleSupportResistanceEvent(SSEEvent event) {
    final sr = parseSupportResistance(event.data);
    if (sr == null) return;

    final existing = pendingSupportResistance[sr.stock];
    if (existing == null || existing.datetime != sr.datetime) {
      pendingSupportResistance[sr.stock] = sr;
    } else {
      pendingSupportResistance[sr.stock] = mergeSupportResistance(existing, sr);
    }
  }

  /// 处理 strategy_info 事件
  void handleStrategyInfoEvent(SSEEvent event) {
    final map = decodeJsonMap(event.data);
    if (map != null) {
      pendingStrategyJson = map;
    }
  }

  /// 获取待处理的技术指标组列表
  List<TechnicalIndicatorGroup> getPendingIndicatorGroups() {
    return pendingIndicatorGroups.entries
        .map(
          (e) => TechnicalIndicatorGroup(
            title: e.key,
            items: e.value,
          ),
        )
        .toList(growable: false)
      ..sort((a, b) => a.title.compareTo(b.title));
  }

  /// 获取待处理的指标时间文本
  String getPendingIndicatorTimeText() {
    final dt = pendingIndicatorDatetime;
    final tick = pendingIndicatorTickInterval;
    return (dt != null && dt.isNotEmpty && tick != null && tick.isNotEmpty)
        ? '$dt ($tick)'
        : (dt ?? '');
  }

  /// 清空技术指标待处理状态
  void clearPendingIndicators() {
    pendingIndicatorKeys.clear();
    pendingIndicatorGroups.clear();
    pendingIndicatorStock = null;
    pendingIndicatorDatetime = null;
    pendingIndicatorTickInterval = null;
    pendingIndicatorTitle = null;
  }

  /// 清空支撑阻力待处理状态
  void clearPendingSupportResistance() {
    pendingSupportResistance.clear();
  }

  /// 清空策略待处理状态
  void clearPendingStrategy() {
    pendingStrategyJson = null;
  }

  /// 清空图表待处理状态
  void clearPendingChart() {
    pendingChartSymbol = null;
  }
}

// ==================== 数据模型 ====================

/// Plan 消息数据
class PlanMessageData {
  const PlanMessageData({
    required this.taskId,
    required this.message,
    required this.isCompleted,
  });

  final String taskId;
  final String message;
  final bool isCompleted;

  PlanMessageData copyWith({bool? isCompleted}) {
    return PlanMessageData(
      taskId: taskId,
      message: message,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// 技术指标解析结果
class TechnicalIndicatorData {
  const TechnicalIndicatorData({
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

// ==================== 工具函数 ====================

/// 解码 JSON Map
Map<String, dynamic>? decodeJsonMap(Uint8List data) {
  try {
    final text = utf8.decode(data, allowMalformed: true);
    final obj = jsonDecode(text);
    if (obj is Map<String, dynamic>) return obj;
  } catch (_) {}
  return null;
}

/// 从 JSON 中提取股票代码
String? extractSymbolFromJson(Uint8List data) {
  final map = decodeJsonMap(data);
  if (map == null) return null;
  final v = map['stock'] ?? map['symbol'] ?? map['ticker'];
  final s = v?.toString().trim();
  if (s == null || s.isEmpty) return null;
  return s;
}

/// 解析技术指标
TechnicalIndicatorData? parseTechnicalIndicator(Uint8List data) {
  final map = decodeJsonMap(data);
  if (map == null) return null;

  final key = map['key']?.toString();
  final groupLabel = map['group_label']?.toString();
  final shortLabel = map['short_label']?.toString();
  final tickInterval = map['tick_interval']?.toString();
  final datetime = map['datetime']?.toString();
  final stock = map['stock']?.toString();
  final title = map['title']?.toString();

  final value = toDouble(map['value']);
  if (key == null || key.isEmpty) return null;
  if (groupLabel == null || groupLabel.isEmpty) return null;
  if (shortLabel == null || shortLabel.isEmpty) return null;
  if (tickInterval == null || tickInterval.isEmpty) return null;
  if (datetime == null || datetime.isEmpty) return null;
  if (stock == null || stock.isEmpty) return null;
  if (title == null || title.isEmpty) return null;
  if (value == null) return null;

  return TechnicalIndicatorData(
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

/// 格式化指标值
String formatIndicatorValue(double v) {
  final fixed = v.toStringAsFixed(4);
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// 转换为 double
double? toDouble(Object? v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

/// 转换为 int
int? toInt(Object? v) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt();
  return null;
}

/// 解析支撑阻力数据
SupportResistanceData? parseSupportResistance(Uint8List data) {
  final map = decodeJsonMap(data);
  if (map == null) return null;

  final stock = map['stock']?.toString();
  final datetime = map['datetime']?.toString();
  final key = map['key']?.toString();
  final definition = map['definition']?.toString() ?? '';

  final value = toDouble(map['value']);

  final params = map['params'];
  int? level;
  if (params is Map) {
    level = toInt(params['level']);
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

/// 合并支撑阻力数据
SupportResistanceData mergeSupportResistance(SupportResistanceData a, SupportResistanceData b) {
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

/// 规范化股票代码（去除后缀）
String normalizeSymbolForApi(String symbol) {
  final s = symbol.trim();
  if (s.toLowerCase().endsWith('.hk')) return s.substring(0, s.length - 3);
  if (s.toLowerCase().endsWith('.ss')) return s.substring(0, s.length - 3);
  return s;
}

/// 规范化交易所代码
String normalizeExchange(String? exchange, {required String fallbackSymbol}) {
  final symbol = fallbackSymbol.trim();
  final upperSymbol = symbol.toUpperCase();
  if (upperSymbol.startsWith('^')) return 'WI';
  if (upperSymbol.endsWith('.HK')) return 'HK';
  if (upperSymbol.endsWith('.SS')) return 'CN';

  final ex = (exchange ?? '').toUpperCase();
  if (ex == 'NMS' || ex == 'NYSE' || ex == 'NASDAQ' || ex == 'AMEX' || ex == 'US') return 'US';
  if (ex.isNotEmpty) return ex;

  // Fallback: numeric codes are HK by convention.
  final isAllDigits = RegExp(r'^\d+$').hasMatch(symbol);
  return isAllDigits ? 'HK' : 'US';
}
