/// 热门股票项数据模型
class HotStockItem {
  const HotStockItem({
    this.code,
    this.name,
    this.icon,
    this.region,
    this.en,
    this.zhHans,
    this.zhHant,
  });

  factory HotStockItem.fromJson(Map<String, dynamic> json) {
    return HotStockItem(
      code: json['code']?.toString(),
      name: json['name']?.toString(),
      icon: json['icon']?.toString(),
      region: json['region']?.toString(),
      en: json['en']?.toString(),
      zhHans: json['zh_hans']?.toString() ?? json['zhHans']?.toString(),
      zhHant: json['zh_hant']?.toString() ?? json['zhHant']?.toString(),
    );
  }

  final String? code;
  final String? name;
  final String? icon;
  final String? region;
  final String? en;
  final String? zhHans;
  final String? zhHant;
}

/// 热门股票配置内容
class HotStocksContent {
  const HotStocksContent({this.stockList});

  factory HotStocksContent.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      return const HotStocksContent();
    }
    final list = json['stock_list'] ?? json['stockList'];
    if (list is! List) {
      return const HotStocksContent();
    }
    final stocks = <HotStockItem>[];
    for (final e in list) {
      if (e is Map<String, dynamic>) {
        stocks.add(HotStockItem.fromJson(e));
      }
    }
    return HotStocksContent(stockList: stocks);
  }

  final List<HotStockItem>? stockList;
}

/// 页面配置响应
class HotStocksPageConfig {
  const HotStocksPageConfig({this.content});

  factory HotStocksPageConfig.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      return const HotStocksPageConfig();
    }
    final contentJson = json['content'];
    return HotStocksPageConfig(
      content: HotStocksContent.fromJson(contentJson),
    );
  }

  final HotStocksContent? content;
}
