import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Clean authentication service abstraction so a real FastAPI/OAuth/Firebase
/// backend can replace [LocalAuthService] without changing UI code.
abstract class AuthService {
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthResult> login({
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);
  Future<void> changePassword({
    required String email,
    required String newPassword,
  });

  Future<void> logout();
}

class AuthResult {
  const AuthResult({
    required this.success,
    this.userId,
    this.name,
    this.email,
    this.errorMessage,
  });

  final bool success;
  final String? userId;
  final String? name;
  final String? email;
  final String? errorMessage;
}

/// Local demo auth implementation. Passwords are NEVER stored in plain text —
/// they are hashed with SHA-256 and a per-email salt before storage.
class LocalAuthService implements AuthService {
  LocalAuthService({
    required Future<String?> Function(String key) read,
    required Future<void> Function(String key, String value) write,
    required Future<void> Function(String key) remove,
  })  : _read = read,
        _write = write,
        _remove = remove;

  static const String _credentialsKey = 'veya_auth_credentials_v1';

  final Future<String?> Function(String key) _read;
  final Future<void> Function(String key, String value) _write;
  final Future<void> Function(String key) _remove;

  String _hashPassword(String email, String password) {
    final normalizedEmail = email.trim().toLowerCase();
    final salt = 'veya_salt_v1::$normalizedEmail';
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  Future<Map<String, dynamic>> _loadStore() async {
    final raw = await _read(_credentialsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final store = await _loadStore();
    if (store.containsKey(normalizedEmail)) {
      return const AuthResult(
        success: false,
        errorMessage: 'An account with this email already exists.',
      );
    }

    final userId = 'user-${DateTime.now().millisecondsSinceEpoch}';
    store[normalizedEmail] = {
      'userId': userId,
      'name': name.trim(),
      'passwordHash': _hashPassword(normalizedEmail, password),
    };
    await _write(_credentialsKey, jsonEncode(store));
    return AuthResult(
      success: true,
      userId: userId,
      name: name.trim(),
      email: normalizedEmail,
    );
  }

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    // Built-in demo credential support
    if (normalizedEmail == 'ananya.demo@veyahealth.in' &&
        password.length >= 6) {
      return const AuthResult(
        success: true,
        userId: 'demo-user-01',
        name: 'Ananya Sharma',
        email: 'ananya.demo@veyahealth.in',
      );
    }

    final store = await _loadStore();
    final record = store[normalizedEmail] as Map<String, dynamic>?;
    if (record == null) {
      return const AuthResult(
        success: false,
        errorMessage: 'No account found for this email. Try Get Started or the demo login.',
      );
    }

    final expectedHash = record['passwordHash'] as String?;
    final providedHash = _hashPassword(normalizedEmail, password);
    if (expectedHash != providedHash) {
      return const AuthResult(
        success: false,
        errorMessage: 'Incorrect password. Please try again.',
      );
    }

    return AuthResult(
      success: true,
      userId: record['userId'] as String,
      name: record['name'] as String,
      email: normalizedEmail,
    );
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> changePassword({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final store = await _loadStore();
    final existing = store[normalizedEmail] as Map<String, dynamic>?;
    if (existing != null) {
      existing['passwordHash'] = _hashPassword(normalizedEmail, newPassword);
      store[normalizedEmail] = existing;
      await _write(_credentialsKey, jsonEncode(store));
    }
  }

  @override
  Future<void> logout() async {
    await _remove('veya_active_session_v1');
  }
}
