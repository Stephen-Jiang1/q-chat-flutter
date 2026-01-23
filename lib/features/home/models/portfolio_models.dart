class Portfolio {
  const Portfolio({
    required this.id,
    required this.name,
    this.buyingPower,
    this.mode,
    this.currency,
    this.currentCapital,
    this.brokerAccountId,
    this.accountId,
  });

  factory Portfolio.fromJson(Map<String, dynamic> json) {
    // 处理 buyingPower 可能是数字或嵌套对象的情况
    double? buyingPower;
    final bp = json['buyingpower'] ?? json['buyingPower'];
    if (bp is num) {
      buyingPower = bp.toDouble();
    } else if (bp is Map) {
      buyingPower = _toDouble(bp['value']);
    } else if (bp is String) {
      buyingPower = double.tryParse(bp);
    }

    return Portfolio(
      id: json['portfolio_id']?.toString() ?? 
          json['portfolioId']?.toString() ?? 
          json['_id']?.toString() ?? 
          json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unnamed',
      buyingPower: buyingPower,
      mode: json['mode']?.toString(),
      currency: json['currency']?.toString(),
      currentCapital: _toDouble(json['current_capital'] ?? json['currentCapital']),
      brokerAccountId: json['broker_account_id']?.toString() ?? json['brokerAccountId']?.toString(),
      accountId: json['account_id']?.toString() ?? json['accountId']?.toString(),
    );
  }

  final String id;
  final String name;
  final double? buyingPower;
  final String? mode;
  final String? currency;
  final double? currentCapital;
  final String? brokerAccountId;
  final String? accountId;

  Map<String, dynamic> toJson() {
    return {
      'portfolio_id': id,
      'name': name,
      'buyingpower': buyingPower,
      'mode': mode,
      'currency': currency,
      'current_capital': currentCapital,
      'broker_account_id': brokerAccountId,
      'account_id': accountId,
    };
  }
}

double? _toDouble(Object? v) {
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}
