import '../../core/auth/token_manager.dart';
import '../../core/networking/api.dart';
import '../../core/networking/api_client.dart';
import '../../core/networking/api_exception.dart';
import 'models/email_auth_response.dart';
import 'models/login_data.dart';
import 'models/login_request.dart';

class AuthService {
  AuthService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient.shared;

  final ApiClient _apiClient;

  Future<EmailAuthResponse> emailAuth({required String email}) async {
    final result = await _apiClient.request<EmailAuthResponse>(
      Api.emailAuth(),
      body: {'email': email},
      decoder: (json) {
        if (json is Map<String, Object?>) {
          return EmailAuthResponse.fromJson(json);
        }
        if (json is Map<String, dynamic>) {
          return EmailAuthResponse.fromJson(json.cast<String, Object?>());
        }
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
    );
    return result;
  }

  Future<LoginData> login(LoginRequest request) async {
    final data = await _apiClient.requestEnvelope<LoginData>(
      Api.login(),
      body: request.toJson(),
      dataDecoder: (json) => LoginData.fromJson(json),
    );

    final token = data.accessToken;
    if (token == null || token.isEmpty) {
      throw NoDataException(message: 'Missing accessToken');
    }

    TokenManager.shared.setTokens(access: token, refresh: data.refreshToken);
    TokenManager.shared.setUserId(data.id);

    return data;
  }

  Future<bool> sendCode({required String email, String? purpose}) async {
    final resp = await _apiClient.request<Map<String, dynamic>>(
      Api.sendCode(email: email, purpose: purpose),
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
      suppressGlobalError: true,
    );
    return resp['success'] == true;
  }

  Future<void> verifyCode({required String email, required String code}) async {
    final resp = await _apiClient.request<Map<String, dynamic>>(
      Api.verifyCode(email: email, code: code),
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
      suppressGlobalError: true,
    );

    final success = resp['success'] == true;
    if (success) return;

    final msg = (resp['message'] is String && (resp['message'] as String).isNotEmpty)
        ? resp['message'] as String
        : (resp['error'] is String && (resp['error'] as String).isNotEmpty)
            ? resp['error'] as String
            : '验证码验证失败';
    throw ApiException(statusCode: 200, message: msg, body: resp);
  }

  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    final payload = <String, Object?>{
      'email': email,
      'password': password,
      'referralCode': '',
      'firstName': firstName,
      'lastName': lastName,
      'birthDate': '2000-01-01 08:00:00',
      'country': 'HK',
      'experience': '我是投资新手',
      'income': 'N/A',
      'investableIncome': '<5,000 HKD',
      'frequency': 'N/A',
      'conditions': true,
      'promotions': false,
      'event': '',
      'status': 'active',
    };

    final resp = await _apiClient.request<Map<String, dynamic>>(
      Api.register(),
      body: payload,
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
    );

    final success = resp['success'] == true;
    if (success) return;

    final msg = (resp['message'] is String && (resp['message'] as String).isNotEmpty)
        ? resp['message'] as String
        : (resp['error'] is String && (resp['error'] as String).isNotEmpty)
            ? resp['error'] as String
            : '注册失败';
    throw ApiException(statusCode: 200, message: msg, body: resp);
  }

  /// Request a reset-password email.
  ///
  /// Mirrors iOS `AuthService.resetPassword(email:)`:
  /// POST `/account/reset-password` with body `{ email }`.
  Future<void> resetPassword({required String email}) async {
    final resp = await _apiClient.request<Map<String, dynamic>>(
      Api.resetPassword(),
      body: {'email': email},
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
      suppressGlobalError: true,
    );

    final success = resp['success'] == true;
    if (success) return;

    final msg = (resp['message'] is String && (resp['message'] as String).isNotEmpty)
        ? resp['message'] as String
        : (resp['error'] is String && (resp['error'] as String).isNotEmpty)
            ? resp['error'] as String
            : '重置密码失败';
    throw ApiException(statusCode: 200, message: msg, body: resp);
  }

  /// Set a new password using reset token.
  ///
  /// Mirrors iOS `AuthService.resetPasswordUpdate(token:new:)`:
  /// POST `/account/update-password` with body `{ resetToken, password }`.
  Future<void> resetPasswordUpdate({required String token, required String newPassword}) async {
    final resp = await _apiClient.request<Map<String, dynamic>>(
      Api.resetPasswordUpdate(),
      body: {
        'resetToken': token,
        'password': newPassword,
      },
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
      suppressGlobalError: true,
    );

    final success = resp['success'] == true;
    if (success) return;

    final msg = (resp['message'] is String && (resp['message'] as String).isNotEmpty)
        ? resp['message'] as String
        : (resp['error'] is String && (resp['error'] as String).isNotEmpty)
            ? resp['error'] as String
            : '重置密码失败';
    throw ApiException(statusCode: 200, message: msg, body: resp);
  }

  /// Change password (requires old password).
  ///
  /// Mirrors iOS `AuthService.changePassword(old:new:)`:
  /// POST `/account/change-password` with body `{ oldPassword, newPassword }`.
  Future<void> changePassword({required String oldPassword, required String newPassword}) async {
    final resp = await _apiClient.request<Map<String, dynamic>>(
      Api.changePassword(),
      body: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
      decoder: (json) {
        if (json is Map<String, dynamic>) return json;
        if (json is Map<String, Object?>) return json.cast<String, dynamic>();
        throw DecodingException(error: ArgumentError('Expected object json'));
      },
      allowEmptyBody: false,
      suppressGlobalError: true,
    );

    final success = resp['success'] == true;
    if (success) return;

    final msg = (resp['message'] is String && (resp['message'] as String).isNotEmpty)
        ? resp['message'] as String
        : (resp['error'] is String && (resp['error'] as String).isNotEmpty)
            ? resp['error'] as String
            : '修改密码失败';
    throw ApiException(statusCode: 200, message: msg, body: resp);
  }
}
