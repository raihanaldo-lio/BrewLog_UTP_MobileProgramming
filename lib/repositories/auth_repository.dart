import '../core/constants.dart';
import '../models/account.dart';
import '../services/local_storage_service.dart';

class AuthRepository {
  AuthRepository(this._storage);

  final LocalStorageService _storage;

  Account? loadAccount() {
    final raw = _storage.readJson(StorageKeys.account);
    if (raw is! Map) return null;
    try {
      return Account.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveAccount(Account account) =>
      _storage.writeJson(StorageKeys.account, account.toJson());

  Future<bool> deleteAccount() => _storage.remove(StorageKeys.account);

  /// 'user' | 'guest' | null
  String? loadSession() {
    final value = _storage.readString(StorageKeys.session);
    return (value == 'user' || value == 'guest') ? value : null;
  }

  Future<bool> saveSession(String? session) {
    if (session == null) return _storage.remove(StorageKeys.session);
    return _storage.writeString(StorageKeys.session, session);
  }
}
