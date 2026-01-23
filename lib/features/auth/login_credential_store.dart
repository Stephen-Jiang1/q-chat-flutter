import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 登录凭证模型
class LoginCredential {
  const LoginCredential({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  Map<String, String> toMap() {
    return {
      'email': email,
      'password': password,
    };
  }

  factory LoginCredential.fromMap(Map<String, String> map) {
    return LoginCredential(
      email: map['email'] ?? '',
      password: map['password'] ?? '',
    );
  }
}

/// 登录凭证存储 - 使用安全存储（对齐iOS Keychain）
class LoginCredentialStore {
  LoginCredentialStore._();

  static final LoginCredentialStore shared = LoginCredentialStore._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  static const _keyEmail = 'login_credential_email';
  static const _keyPassword = 'login_credential_password';

  /// 加载保存的凭证
  Future<LoginCredential?> load() async {
    try {
      final email = await _storage.read(key: _keyEmail);
      final password = await _storage.read(key: _keyPassword);

      if (email != null && email.isNotEmpty && 
          password != null && password.isNotEmpty) {
        return LoginCredential(email: email, password: password);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 保存凭证到安全存储
  Future<void> save({required String email, required String password}) async {
    try {
      await _storage.write(key: _keyEmail, value: email);
      await _storage.write(key: _keyPassword, value: password);
    } catch (e) {
      // 保存失败，静默处理
    }
  }

  /// 清除已保存的凭证
  Future<void> clear() async {
    try {
      await _storage.delete(key: _keyEmail);
      await _storage.delete(key: _keyPassword);
    } catch (e) {
      // 清除失败，静默处理
    }
  }
}
