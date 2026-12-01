import 'package:flutter/foundation.dart';

import '../models/account.dart';
import '../repositories/auth_repository.dart';
import '../services/password_hasher.dart';

/// Local-only sign in. One account per browser; a guest mode skips it.
/// Used by the router to protect every page except /login.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo)
    : _account = _repo.loadAccount(),
      _session = _repo.loadSession();

  final AuthRepository _repo;
  Account? _account;
  String? _session; // 'user' | 'guest' | null

  bool get hasAccount => _account != null;
  bool get isLoggedIn => _session == 'user' && _account != null;
  bool get isGuest => _session == 'guest';
  bool get isAuthenticated => isLoggedIn || isGuest;

  String? get email => _account?.email;
  String? get accountName => _account?.name;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static bool isValidEmail(String value) =>
      _emailPattern.hasMatch(value.trim());

  /// Returns an error message, or null on success.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_account != null) {
      return 'An account already exists on this device. Please log in.';
    }
    // Give the UI a moment to paint its progress indicator before hashing.
    await Future<void>.delayed(const Duration(milliseconds: 60));

    final salt = PasswordHasher.newSalt();
    final account = Account(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      salt: salt,
      passwordHash: PasswordHasher.hash(password, salt),
    );
    if (!await _repo.saveAccount(account)) {
      return 'Could not save the account in this browser.';
    }
    _account = account;
    _session = 'user';
    await _repo.saveSession('user');
    notifyListeners();
    return null;
  }

  /// Returns an error message, or null on success.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final account = _account;
    if (account == null) {
      return 'There is no account on this device yet. Create one first.';
    }
    await Future<void>.delayed(const Duration(milliseconds: 60));

    final emailOk = account.email == email.trim().toLowerCase();
    final passwordOk = PasswordHasher.verify(
      password,
      account.salt,
      account.passwordHash,
    );
    if (!emailOk || !passwordOk) return 'Email or password is incorrect.';

    _session = 'user';
    await _repo.saveSession('user');
    notifyListeners();
    return null;
  }

  Future<void> continueAsGuest() async {
    _session = 'guest';
    await _repo.saveSession('guest');
    notifyListeners();
  }

  /// Ends the session. The account, journal and favorites stay on the device.
  Future<void> logout() async {
    _session = null;
    await _repo.saveSession(null);
    notifyListeners();
  }

  /// Removes the account from this device (journal and favorites are kept).
  Future<void> deleteAccount() async {
    _account = null;
    _session = null;
    await _repo.deleteAccount();
    await _repo.saveSession(null);
    notifyListeners();
  }
}
