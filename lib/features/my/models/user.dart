/// 用户模型 - 对齐 iOS User model
class User {
  final String id;
  final String email;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? currentPlan;
  final bool? hasPassedRiskEvaluation;
  final String? avatarUrl;

  User({
    required this.id,
    required this.email,
    this.username,
    this.firstName,
    this.lastName,
    this.currentPlan,
    this.hasPassedRiskEvaluation,
    this.avatarUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      username: json['username'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      currentPlan: json['currentPlan'] as String?,
      hasPassedRiskEvaluation: json['riskEvaluationPassed'] as bool? ?? json['hasPassedRiskEvaluation'] as bool?,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  /// 获取显示名称 - 对齐 iOS 逻辑
  /// 优先顺序：username > (firstName + lastName) > email 前缀
  String get displayName {
    if (username != null && username!.isNotEmpty) {
      return username!;
    }
    final first = firstName?.trim() ?? '';
    final last = lastName?.trim() ?? '';
    final combined = [first, last].where((s) => s.isNotEmpty).join(' ');
    if (combined.isNotEmpty) {
      return combined;
    }
    final atIndex = email.indexOf('@');
    if (atIndex > 0) {
      return email.substring(0, atIndex);
    }
    return email;
  }

  /// 获取订阅计划显示名称 - 对齐 iOS 逻辑
  String get planDisplayName {
    switch ((currentPlan ?? '').toLowerCase()) {
      case 'basic':
        return 'Free';
      case 'future':
        return 'Essential';
      case 'pro':
        return 'Plus';
      case 'premium':
        return 'Ultimate';
      default:
        return 'Free';
    }
  }
}
