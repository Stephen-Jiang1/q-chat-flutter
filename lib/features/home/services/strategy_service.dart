import 'package:flutter/foundation.dart';

import '../../../core/networking/api.dart';
import '../../../core/networking/api_client.dart';
import '../models/strategy_models.dart';
import '../models/portfolio_models.dart';

class StrategyService {
  StrategyService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient.shared;

  final ApiClient _apiClient;

  Future<List<StockSearchResult>> searchStocks({required String query}) async {
    final data = await _apiClient.requestEnvelope<List<StockSearchResult>>(
      Api.searchStocks(query: query),
      dataDecoder: (json) {
        if (json is List) {
          return json
              .whereType<Map>()
              .map((e) => StockSearchResult.fromJson(e.cast<String, dynamic>()))
              .toList(growable: false);
        }
        return const <StockSearchResult>[];
      },
    );
    return data;
  }

  Future<StrategyAnalysisResult?> analyseCondition({
    String? chatId,
    required String sentence,
  }) async {
    try {
      final data = await _apiClient.requestEnvelope<StrategyAnalysisResult>(
        Api.analyseStrategyCondition(),
        body: <String, Object?>{
          'chatId': chatId,
          'sentence': sentence,
        },
        dataDecoder: (json) {
          if (json is Map<String, dynamic>) {
            return StrategyAnalysisResult.fromJson(json);
          }
          if (json is Map) {
            return StrategyAnalysisResult.fromJson(json.cast<String, dynamic>());
          }
          return const StrategyAnalysisResult(conditionsNaturalLanguage: null);
        },
      );
      return data;
    } catch (e) {
      debugPrint('analyseCondition error: $e');
      rethrow;
    }
  }

  Future<void> updateStrategy({
    required String strategyId,
    String? name,
  }) async {
    await _apiClient.requestEnvelope<void>(
      Api.updateStrategy(strategyId: strategyId),
      body: <String, Object?>{
        if (name != null) 'name': name,
      },
      dataDecoder: (_) {},
    );
  }

  /// 获取组合列表
  Future<List<Portfolio>> getPortfolios({String? mode, String? type, List<String>? fields}) async {
    final data = await _apiClient.requestEnvelope<List<Portfolio>>(
      Api.strategyPortfolio(mode: mode, type: type, fields: fields),
      dataDecoder: (json) {
        // 处理嵌套结构: { "portfolios": [...] }
        List<dynamic>? portfoliosList;
        if (json is Map) {
          portfoliosList = json['portfolios'] as List<dynamic>?;
        } else if (json is List) {
          portfoliosList = json;
        }
        
        if (portfoliosList != null) {
          return portfoliosList
              .whereType<Map>()
              .map((e) => Portfolio.fromJson(e.cast<String, dynamic>()))
              .toList(growable: false);
        }
        return const <Portfolio>[];
      },
    );
    return data;
  }

  /// 获取股票价格
  /// 对齐iOS：API只支持单个symbol查询，传入的symbols列表会被当作单个值
  /// API响应格式：{"data": {"prices": {"9988.HK": 164.8}}}
  Future<Map<String, double>> getStockPrices(List<String> symbols) async {
    if (symbols.isEmpty) return {};

    // 注意：虽然参数是List，但API实际上只支持单个symbol
    // 调用者应该逐个调用此方法，而不是批量传入
    final symbolsParam = symbols.first;  // 只取第一个
    
    try {
      final data = await _apiClient.requestEnvelope<Map<String, double>>(
        Api.stockPrice(symbols: symbolsParam),
        dataDecoder: (json) {
          final prices = <String, double>{};
          
          // 对齐iOS：尝试两种解析方式
          // 1. 直接解析 data 为 Map<String, Double>
          if (json is Map) {
            // 检查是否有 prices 字段（嵌套结构）
            if (json.containsKey('prices') && json['prices'] is Map) {
              final pricesMap = json['prices'] as Map;
              for (final entry in pricesMap.entries) {
                final symbol = entry.key.toString();
                final priceValue = entry.value;
                if (priceValue is num) {
                  prices[symbol] = priceValue.toDouble();
                }
              }
            } else {
              // 直接从 json 中提取（平铺结构）
              for (final entry in json.entries) {
                final symbol = entry.key.toString();
                final priceValue = entry.value;
                if (priceValue is num) {
                  prices[symbol] = priceValue.toDouble();
                }
              }
            }
          }
          
          debugPrint('[StrategyService] Parsed prices: $prices');
          return prices;
        },
      );
      return data;
    } catch (e) {
      debugPrint('[StrategyService] getStockPrices error for $symbolsParam: $e');
      rethrow;
    }
  }

  /// 创建策略
  Future<void> createStrategy({
    required StrategyInfo strategyInfo,
    required String portfolioId,
    required double initialCash,
    required String currency,
    String? mode,  // 对齐iOS：PAPER 或 LIVE
  }) async {
    await _apiClient.requestEnvelope<void>(
      Api.createStrategy(),
      body: <String, Object?>{
        'strategyId': strategyInfo.strategyId,
        'name': strategyInfo.name,
        'portfolioId': portfolioId,
        'initialCash': initialCash,
        'currency': currency,
        'mode': mode?.toUpperCase() ?? 'PAPER',  // 对齐iOS：使用大写的 PAPER 或 LIVE
        'strategylets': strategyInfo.items.map((item) => {
          'conditionsNaturalLanguage': item.conditionsNaturalLanguage,
          'conditions': item.conditions.map((c) => {
            'target': {'label': c.targetLabel},
            'source': {'label': c.sourceLabel},
            'operator': {'label': c.operatorLabel},
          }).toList(),
          'action': {
            'key': item.action?.key,
            'label': item.action?.label,
            'stocks': item.action?.stocks.map((s) => {
              'symbol': s.symbol,
              'quantity': s.quantity,
              'region': s.region,
            }).toList(),
          },
        }).toList(),
      },
      dataDecoder: (_) {},
    );
  }
}
