class LoginData {
  LoginData({
    required this.id,
    required this.username,
    required this.email,
    required this.status,
    required this.currentPlan,
    required this.accessToken,
    required this.refreshToken,
  });

  /// Mirrors iOS `LoginData._id`
  final String? id;
  final String? username;
  final String? email;
  final String? status;
  final String? currentPlan;
  final String? accessToken;
  final String? refreshToken;

  factory LoginData.fromJson(Object? json) {
    final map = json is Map<String, dynamic> ? json : <String, dynamic>{};

    return LoginData(
      id: map['_id'] as String?,
      username: map['username'] as String?,
      email: map['email'] as String?,
      status: map['status'] as String?,
      currentPlan: map['currentPlan'] as String?,
      accessToken: map['accessToken'] as String?,
      refreshToken: map['refreshToken'] as String?,
    );
  }
}
