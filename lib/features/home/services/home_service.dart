import '../../../core/networking/api_client.dart';
import '../../../core/networking/endpoint.dart';
import '../../../core/networking/http_method.dart';
import '../models/hot_stocks_models.dart';

class PageConfigEnvelope<T> {
  const PageConfigEnvelope({
    required this.success,
    required this.data,
    this.message,
  });

  factory PageConfigEnvelope.fromJson(Object? json, T Function(Object?) dataDecoder) {
    final map = (json is Map<String, dynamic>) ? json : <String, dynamic>{};
    return PageConfigEnvelope<T>(
      success: map['success'] as bool? ?? false,
      data: dataDecoder(map['data']),
      message: map['message']?.toString(),
    );
  }

  final bool success;
  final T? data;
  final String? message;
}

class HomeService {
  final ApiClient _apiClient = ApiClient.shared;

  Future<List<HotStockItem>> fetchHotStocksConfig({
    String page = 'home_page',
    String configId = 'hot_stocks',
  }) async {
    try {
      final endpoint = Endpoint(
        path: '/common/page-config',
        method: HttpMethod.get,
        requiresAuth: false,
        queryParameters: {
          'page': page,
          'config_id': configId,
        },
      );

      final envelope = await _apiClient.request<PageConfigEnvelope<HotStocksPageConfig?>>(
        endpoint,
        decoder: (json) => PageConfigEnvelope<HotStocksPageConfig?>.fromJson(
          json,
          (data) => data != null ? HotStocksPageConfig.fromJson(data) : null,
        ),
      );

      if (envelope.success && envelope.data != null) {
        return envelope.data!.content?.stockList ?? [];
      }

      // 返回fallback mock数据
      return _getMockHotStocks();
    } catch (e) {
      print('Failed to fetch hot stocks: $e');
      // API失败时返回mock数据
      return _getMockHotStocks();
    }
  }

  static const _s3Base = 'https://quantphemes-public-res.s3.ap-southeast-1.amazonaws.com/stock_symbol';

  /// Mock热门股票数据（API不可用时使用）
  List<HotStockItem> _getMockHotStocks() {
    return const [
      // 港股
      HotStockItem(code: '9988', name: 'BABA-W', icon: '$_s3Base/ic_alibaba.svg', region: 'HK', en: 'BABA-W', zhHans: '阿里巴巴', zhHant: '阿里巴巴'),
      HotStockItem(code: '3690', name: '美團', icon: '$_s3Base/ic_meituan.svg', region: 'HK', en: 'Meituan', zhHans: '美团', zhHant: '美團'),
      HotStockItem(code: '9992', name: 'POP MART', icon: '$_s3Base/ic_popmart.svg', region: 'HK', en: 'POP MART', zhHans: '泡泡玛特', zhHant: '泡泡瑪特'),
      HotStockItem(code: '700', name: '騰訊', icon: '$_s3Base/ic_tencent.svg', region: 'HK', en: 'Tencent', zhHans: '腾讯', zhHant: '騰訊'),
      HotStockItem(code: '1810', name: '小米', icon: '$_s3Base/ic_xiaomi.svg', region: 'HK', en: 'Xiaomi', zhHans: '小米', zhHant: '小米'),
      // 美股
      HotStockItem(code: 'AAPL', name: 'Apple', icon: '$_s3Base/ic_apple.svg', region: 'US', en: 'Apple', zhHans: '苹果', zhHant: '蘋果'),
      HotStockItem(code: 'TSLA', name: 'Tesla', icon: '$_s3Base/ic_tesla.svg', region: 'US', en: 'Tesla', zhHans: '特斯拉', zhHant: '特斯拉'),
      HotStockItem(code: 'NVDA', name: 'NVIDIA', icon: '$_s3Base/ic_nvidia.svg', region: 'US', en: 'NVIDIA', zhHans: '英伟达', zhHant: '輝達'),
      HotStockItem(code: 'MSFT', name: 'Microsoft', icon: '$_s3Base/ic_microsoft.svg', region: 'US', en: 'Microsoft', zhHans: '微软', zhHant: '微軟'),
      HotStockItem(code: 'META', name: 'Meta', icon: '$_s3Base/ic_meta.svg', region: 'US', en: 'Meta', zhHans: 'Meta', zhHant: 'Meta'),
    ];
  }
}
