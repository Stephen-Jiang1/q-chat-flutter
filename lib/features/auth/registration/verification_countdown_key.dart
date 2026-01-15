String _normalizeEmail(String email) => email.trim().toLowerCase();

/// Keys used by the verification code cooldown mechanism.
///
/// Mirrors iOS behavior for register email: device-wide cooldown (single key),
/// and remembers the last email used to prevent switching emails to bypass.
class VerificationCountdownKey {
  VerificationCountdownKey._();

  static const String _registerEmailKey = 'register_email';
  static String? _registerEmailLastEmail;

  static String registerEmail(String email) => _registerEmailKey;

  static void setRegisterEmailLastEmail(String email) {
    _registerEmailLastEmail = _normalizeEmail(email);
  }

  static String? registerEmailLastEmail() => _registerEmailLastEmail;

  static String normalizedEmail(String email) => _normalizeEmail(email);
}
