import 'package:flutter/foundation.dart';

import '../ui/widgets/strategy_card.dart';

class StrategyInfo {
  const StrategyInfo({
    required this.strategyId,
    required this.name,
    required this.items,
  });

  factory StrategyInfo.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['strategylets'] is List)
        ? (json['strategylets'] as List)
        : (json['components'] is List)
            ? (json['components'] as List)
            : const [];

    final items = <Strategylet>[];
    for (final e in rawItems) {
      if (e is Map<String, dynamic>) {
        items.add(Strategylet.fromJson(e));
      } else if (e is Map) {
        items.add(Strategylet.fromJson(e.cast<String, dynamic>()));
      }
    }

    return StrategyInfo(
      strategyId: json['strategy_id']?.toString() ?? json['strategyId']?.toString(),
      name: json['name']?.toString(),
      items: items,
    );
  }

  final String? strategyId;
  final String? name;
  final List<Strategylet> items;

  StrategyStock? get headerStock {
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

      for (final c in it.conditions) {
        final rendered = c.renderedText;
        if (rendered.isNotEmpty) lines.add(rendered);
      }
    }

    return lines.where((e) => e.trim().isNotEmpty).toList(growable: false);
  }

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

class Strategylet {
  const Strategylet({
    required this.conditionsNaturalLanguage,
    required this.conditions,
    required this.action,
  });

  factory Strategylet.fromJson(Map<String, dynamic> json) {
    final rawConditions = (json['conditions'] is List) ? (json['conditions'] as List) : const [];
    final conditions = <StrategyCondition>[];
    for (final e in rawConditions) {
      if (e is Map<String, dynamic>) {
        conditions.add(StrategyCondition.fromJson(e));
      } else if (e is Map) {
        conditions.add(StrategyCondition.fromJson(e.cast<String, dynamic>()));
      }
    }

    final actionJson = json['action'];
    StrategyAction? action;
    if (actionJson is Map<String, dynamic>) {
      action = StrategyAction.fromJson(actionJson);
    } else if (actionJson is Map) {
      action = StrategyAction.fromJson(actionJson.cast<String, dynamic>());
    }

    return Strategylet(
      conditionsNaturalLanguage: json['conditions_natural_language']?.toString(),
      conditions: conditions,
      action: action,
    );
  }

  final String? conditionsNaturalLanguage;
  final List<StrategyCondition> conditions;
  final StrategyAction? action;
}

class StrategyAction {
  const StrategyAction({
    required this.key,
    required this.label,
    required this.stocks,
  });

  factory StrategyAction.fromJson(Map<String, dynamic> json) {
    final raw = (json['stocks'] is List) ? (json['stocks'] as List) : const [];
    final stocks = <StrategyStock>[];
    for (final e in raw) {
      if (e is Map<String, dynamic>) {
        stocks.add(StrategyStock.fromJson(e));
      } else if (e is Map) {
        stocks.add(StrategyStock.fromJson(e.cast<String, dynamic>()));
      }
    }
    return StrategyAction(
      key: json['key']?.toString(),
      label: json['label']?.toString(),
      stocks: stocks,
    );
  }

  final String? key;
  final String? label;
  final List<StrategyStock> stocks;

  bool get isBuy => (key ?? '').toLowerCase() == 'buy';
  bool get isSell => (key ?? '').toLowerCase() == 'sell';
}

class StrategyStock {
  const StrategyStock({
    required this.symbol,
    required this.quantity,
    required this.region,
  });

  factory StrategyStock.fromJson(Map<String, dynamic> json) {
    return StrategyStock(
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

class StrategyCondition {
  const StrategyCondition({
    required this.targetLabel,
    required this.sourceLabel,
    required this.operatorLabel,
  });

  factory StrategyCondition.fromJson(Map<String, dynamic> json) {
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

    return StrategyCondition(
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

class StrategyAnalysisResult {
  const StrategyAnalysisResult({
    required this.conditionsNaturalLanguage,
  });

  factory StrategyAnalysisResult.fromJson(Map<String, dynamic> json) {
    return StrategyAnalysisResult(
      conditionsNaturalLanguage: json['conditionsNaturalLanguage']?.toString() ??
          json['conditions_natural_language']?.toString(),
    );
  }

  final String? conditionsNaturalLanguage;
}

class StockSearchResult {
  const StockSearchResult({
    required this.symbol,
    required this.ticker,
    required this.name,
    required this.nameCn,
    required this.exchange,
    required this.lotSize,
    required this.tradable,
  });

  factory StockSearchResult.fromJson(Map<String, dynamic> json) {
    return StockSearchResult(
      symbol: json['symbol']?.toString() ?? '',
      ticker: json['ticker']?.toString() ?? '',
      name: json['name']?.toString(),
      nameCn: json['name_cn']?.toString(),
      exchange: json['exchange']?.toString(),
      lotSize: _toInt(json['lotSize']),
      tradable: json['tradable'] is bool ? json['tradable'] as bool : null,
    );
  }

  final String symbol;
  final String ticker;
  final String? name;
  final String? nameCn;
  final String? exchange;
  final int? lotSize;
  final bool? tradable;
}

extension ListFirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

int? _toInt(Object? v) {
  if (v is int) return v;
  if (v is double) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt();
  return null;
}

double? _toDouble(Object? v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

@immutable
class StrategyConditionData {
  const StrategyConditionData({
    required this.text,
    this.actionKey,
    this.actionLabel,
  });

  final String text;
  final String? actionKey;
  final String? actionLabel;

  bool get isBuy => (actionKey ?? '').toLowerCase() == 'buy';
  bool get isSell => (actionKey ?? '').toLowerCase() == 'sell';
  bool get isStopLoss => (actionKey ?? '').toLowerCase() == 'stop_loss';
  bool get isTakeProfit => (actionKey ?? '').toLowerCase() == 'take_profit';
}
