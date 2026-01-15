import 'dart:convert';

import '../../../core/networking/api.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/networking/api_exception.dart';

class StockDetail {
  const StockDetail({
    required this.symbol,
    required this.exchange,
    required this.timezone,
    required this.exchangeTimezoneName,
  });

  final String symbol;
  final String? exchange;
  final String? timezone;
  final String? exchangeTimezoneName;

  static StockDetail fromJson(Object? json) {
    final map = _unwrapEnvelope(json);
    final symbol = (map['symbol'] ?? map['ticker'] ?? '').toString();
    if (symbol.isEmpty) throw NoDataException(message: 'Missing symbol');

    return StockDetail(
      symbol: symbol,
      exchange: map['exchange']?.toString(),
      timezone: map['timezone']?.toString(),
      exchangeTimezoneName: map['exchangeTimezoneName']?.toString(),
    );
  }
}

class OhlcPoint {
  const OhlcPoint({
    required this.timestamp,
    required this.close,
  });

  final DateTime timestamp;
  final double close;
}

class StocksService {
  StocksService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient.shared;

  final ApiClient _apiClient;

  /// Mirrors iOS `StocksService.fetchStockDetail` (envelope-compatible).
  Future<StockDetail> fetchStockDetail({required String symbol}) async {
    return _apiClient.request<StockDetail>(
      Api.stockDetail(symbol: symbol),
      decoder: (json) => StockDetail.fromJson(json),
      allowEmptyBody: false,
      suppressGlobalError: true,
    );
  }

  /// Mirrors iOS `StocksService.fetchPrices` (envelope A/B + raw map compatible).
  Future<List<OhlcPoint>> fetchPrices({
    required String exchange,
    required String symbol,
    required String interval,
    required String startIso,
    required String endIso,
  }) async {
    final endpoint = Api.stockPrices(
      exchange: exchange,
      symbols: symbol,
      interval: interval,
      start: startIso,
      end: endIso,
    );

    return _apiClient.request<List<OhlcPoint>>(
      endpoint,
      decoder: (json) => _decodeOhlcList(json, symbol: symbol),
      allowEmptyBody: false,
      suppressGlobalError: true,
    );
  }
}

// --- decoding helpers ---

Map<String, dynamic> _unwrapEnvelope(Object? json) {
  if (json is Map<String, dynamic>) {
    if (json['data'] is Map<String, dynamic>) return json['data'] as Map<String, dynamic>;
    return json;
  }
  throw DecodingException(error: ArgumentError('Expected object json'));
}

List<OhlcPoint> _decodeOhlcList(Object? json, {required String symbol}) {
  final root = (json is Map<String, dynamic>) ? json : <String, dynamic>{};

  // Pattern A: { "data": { "info": { "stocks": { "AAPL": {"ohlc": [...] }}}}}
  Object? cursor = root;
  if (cursor is Map<String, dynamic> && cursor['data'] != null) cursor = cursor['data'];

  // envelope A might nest under data.info
  if (cursor is Map<String, dynamic> && cursor['info'] != null) {
    cursor = cursor['info'];
  }

  // Pattern A/B: info.stocks[symbol].ohlc
  if (cursor is Map<String, dynamic>) {
    final stocks = cursor['stocks'];
    if (stocks is Map<String, dynamic>) {
      final series = stocks[symbol] ?? stocks[symbol.toUpperCase()] ?? stocks[symbol.toLowerCase()];
      if (series is Map<String, dynamic>) {
        final ohlc = series['ohlc'];
        if (ohlc is List) {
          return _decodeOhlcFromList(ohlc);
        }
      }
    }
  }

  // Pattern Quant: { "AAPL": [ {"t": "...", "c": 123.4}, ... ] }
  if (root[symbol] is List) {
    return _decodeOhlcFromList(root[symbol] as List);
  }

  // Pattern Quant: { "data": { "AAPL": [ ... ] } }
  if (root['data'] is Map<String, dynamic>) {
    final data = root['data'] as Map<String, dynamic>;
    if (data[symbol] is List) return _decodeOhlcFromList(data[symbol] as List);
  }

  // If server returned plain text, try parse once.
  if (json is String) {
    final obj = jsonDecode(json);
    return _decodeOhlcList(obj, symbol: symbol);
  }

  throw NoDataException(message: 'No OHLC series');
}

List<OhlcPoint> _decodeOhlcFromList(List list) {
  final points = <OhlcPoint>[];
  for (final item in list) {
    if (item is! Map) continue;
    final m = item.cast<String, dynamic>();

    final tsRaw = (m['timestamp'] ?? m['t'])?.toString();
    final closeRaw = m['close'] ?? m['c'];
    if (tsRaw == null) continue;

    final ts = DateTime.tryParse(tsRaw);
    final close = _toDouble(closeRaw);
    if (ts == null || close == null) continue;

    points.add(OhlcPoint(timestamp: ts, close: close));
  }

  points.sort((a, b) => a.timestamp.compareTo(b.timestamp));
  return points;
}

double? _toDouble(Object? v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
