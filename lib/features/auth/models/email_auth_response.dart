class EmailAuthUser {
  const EmailAuthUser({
    this.id,
    this.username,
    this.email,
  });

  final String? id;
  final String? username;
  final String? email;

  factory EmailAuthUser.fromJson(Map<String, Object?> json) {
    return EmailAuthUser(
      id: json['_id'] as String?,
      username: json['username'] as String?,
      email: json['email'] as String?,
    );
  }
}

class EmailAuthResponse {
  const EmailAuthResponse({
    this.success,
    this.message,
    this.exists,
    this.user,
  });

  final bool? success;
  final String? message;
  final bool? exists;
  final EmailAuthUser? user;

  bool get isRegistered => exists == true;

  factory EmailAuthResponse.fromJson(Map<String, Object?> json) {
    final userJson = json['user'];
    return EmailAuthResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      exists: json['exists'] as bool?,
      user: userJson is Map<String, Object?> ? EmailAuthUser.fromJson(userJson) : null,
    );
  }
}
