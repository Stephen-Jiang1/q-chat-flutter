class TokenManager {
  static final TokenManager shared = TokenManager._();
  TokenManager._();

  String? accessToken;
  String? refreshToken;
  String? userId;

  void setTokens({required String? access, required String? refresh}) {
    accessToken = access;
    refreshToken = refresh;
  }

  void setUserId(String? id) {
    userId = id;
  }

  void clear() {
    accessToken = null;
    refreshToken = null;
    userId = null;
  }
}
