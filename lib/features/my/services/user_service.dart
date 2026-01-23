import '../../../core/auth/token_manager.dart';
import '../../../core/networking/api.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/networking/api_exception.dart';
import '../models/user.dart';

/// 用户服务 - 对齐 iOS UserService
class UserService {
  UserService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient.shared;

  final ApiClient _apiClient;

  /// 缓存的当前用户
  User? _cachedUser;
  User? get cachedUser => _cachedUser;

  /// 获取用户信息
  Future<User> fetchUserInfo({String? userId}) async {
    final endpoint = userId != null && userId.isNotEmpty
        ? Api.userInfoById()
        : Api.userInfo();

    final body = userId != null && userId.isNotEmpty ? {'_id': userId} : null;

    final result = await _apiClient.request<Map<String, dynamic>>(
      endpoint,
      body: body,
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
    );

    // 从 data 字段提取用户信息
    final data = result['data'] as Map<String, dynamic>? ?? result;
    final user = User.fromJson(data);
    _cachedUser = user;
    return user;
  }

  /// 获取使用限额
  Future<Map<String, dynamic>> fetchUsageLimits() async {
    final result = await _apiClient.request<Map<String, dynamic>>(
      Api.usageLimits(),
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
    );
    return result;
  }

  /// 更新用户信息
  Future<void> updateUserInfo(Map<String, dynamic> updates) async {
    await _apiClient.request<Map<String, dynamic>>(
      Api.updateUserInfo(),
      body: updates,
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: true,
    );
  }

  /// 生成推荐码
  Future<String?> generateReferralCode() async {
    final result = await _apiClient.request<Map<String, dynamic>>(
      Api.referralGenerateCode(),
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
    );
    return result['referralCode'] as String? ?? result['code'] as String?;
  }

  /// 获取当前订阅
  Future<Map<String, dynamic>> fetchCurrentSubscription() async {
    final result = await _apiClient.request<Map<String, dynamic>>(
      Api.subscriptionCurrent(),
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
    );
    return result;
  }

  /// 取消订阅
  Future<void> cancelSubscription() async {
    await _apiClient.request<Map<String, dynamic>>(
      Api.subscriptionCancel(),
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: true,
    );
  }

  /// 重新订阅
  Future<void> resubscribe() async {
    await _apiClient.request<Map<String, dynamic>>(
      Api.subscriptionResubscribe(),
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: true,
    );
  }

  /// 发送支持消息
  Future<void> sendSupportMessage({
    required String message,
    required String email,
    String? name,
  }) async {
    await _apiClient.request<Map<String, dynamic>>(
      Api.supportMessage(),
      body: {
        'message': message,
        'email': email,
        if (name != null) 'name': name,
      },
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: true,
    );
  }

  /// 登出
  Future<void> logout() async {
    try {
      await _apiClient.request<Map<String, dynamic>>(
        Api.logout(),
        decoder: (json) {
          if (json is Map<String, dynamic>) return json;
          if (json is Map<String, Object?>) return json.cast<String, dynamic>();
          throw DecodingException(error: ArgumentError('Expected object json'));
        },
        allowEmptyBody: true,
      );
    } catch (_) {
      // 忽略登出错误
    } finally {
      // 清除本地 token 和缓存
      TokenManager.shared.clear();
      _cachedUser = null;
    }
  }

  /// 清除缓存
  void clearCache() {
    _cachedUser = null;
  }
}
