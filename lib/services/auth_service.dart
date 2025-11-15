import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Simple in-memory auth service for demo & class projects.
class AuthService {
  // Singleton
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Very simple "database": email -> password
  final Map<String, String> _users = {};

  // 2FA (login) state
  String? _lastTwoFactorCode;
  String? _lastTwoFactorEmail;

  // Reset-password codes: email -> resetCode
  final Map<String, String> _resetCodes = {};

  // =============== BASIC AUTH ===============

  /// Create a new account. Returns null on success, or an error message.
  String? createAccount(String email, String password) {
    if (_users.containsKey(email)) {
      return 'An account with this email already exists.';
    }
    if (email.isEmpty || password.isEmpty) {
      return 'Email and password are required.';
    }
    _users[email] = password;
    return null;
  }

  /// Log in. Returns null on success, or an error message.
  String? login(String email, String password) {
    if (!_users.containsKey(email)) {
      return 'No account found with this email.';
    }
    if (_users[email] != password) {
      return 'Incorrect password.';
    }
    return null;
  }

  // old dummy method – not used anymore, kept so code compiling elsewhere doesn't break
  String? sendPasswordReset(String email) {
    if (!_users.containsKey(email)) {
      return 'No account found with this email.';
    }
    return null;
  }

  // =============== EMAILJS CONFIG ===============

  static const String _emailJsEndpoint =
      'https://api.emailjs.com/api/v1.0/email/send';

  // YOUR IDs from EmailJS:
  static const String _emailJsServiceId = 'service_etra8mc';
  static const String _emailJsTemplateId = 'template_6xr98d9';
  static const String _emailJsPublicKey = 'DKQBYvmxrWMSr7iFU';

  // =============== 2FA (LOGIN) ===============

  /// Generates a 6-digit 2FA code, stores it, and sends it via EmailJS.
  /// Returns null on success, or an error string on failure.
  Future<String?> sendTwoFactorCodeToEmail(String email) async {
    final code = _generate6DigitCode();
    _lastTwoFactorCode = code;
    _lastTwoFactorEmail = email;

    final expiresAt =
        DateTime.now().add(const Duration(minutes: 15)).toLocal().toString();

    return _sendCodeEmail(
      email: email,
      code: code,
      expiresAt: expiresAt,
    );
  }

  String getTwoFactorCode() => _lastTwoFactorCode ?? '';
  String? getLastTwoFactorEmail() => _lastTwoFactorEmail;

  // =============== RESET PASSWORD ===============

  /// Sends a password-reset code to the given email (if the user exists).
  /// Returns null on success, or an error message on failure.
  Future<String?> sendPasswordResetEmail(String email) async {
    if (!_users.containsKey(email)) {
      return 'No account found with this email.';
    }

    final code = _generate6DigitCode();
    _resetCodes[email] = code;

    final expiresAt =
        DateTime.now().add(const Duration(minutes: 15)).toLocal().toString();

    return _sendCodeEmail(
      email: email,
      code: code,
      expiresAt: expiresAt,
    );
  }

  /// Verifies the reset code and, if valid, updates the password.
  /// Returns null on success, or an error string on failure.
  String? resetPasswordWithCode(
    String email,
    String code,
    String newPassword,
  ) {
    if (newPassword.isEmpty) {
      return 'New password cannot be empty.';
    }
    if (!_users.containsKey(email)) {
      return 'No account found with this email.';
    }

    final storedCode = _resetCodes[email];
    if (storedCode == null) {
      return 'No reset request found for this email.';
    }
    if (storedCode != code) {
      return 'Invalid reset code.';
    }

    _users[email] = newPassword;
    _resetCodes.remove(email);
    return null;
  }

  // =============== HELPERS ===============

  String _generate6DigitCode() {
    final rng = Random();
    final n = rng.nextInt(900000) + 100000; // 100000–999999
    return n.toString();
  }

  Future<String?> _sendCodeEmail({
    required String email,
    required String code,
    required String expiresAt,
  }) async {
    final payload = {
      'service_id': _emailJsServiceId,
      'template_id': _emailJsTemplateId,
      'user_id': _emailJsPublicKey,
      'template_params': {
        'to_email': email,
        'code': code,
        'time': expiresAt,
      },
    };

    try {
      final res = await http.post(
        Uri.parse(_emailJsEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (res.statusCode == 200) {
        return null;
      } else {
        return 'EmailJS error (${res.statusCode}): ${res.body}';
      }
    } catch (e) {
      return 'Failed to send email: $e';
    }
  }
}
