import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/app_user.dart';

class SecureSessionStore {
  SecureSessionStore(this._storage);

  static const _idKey = 'auth.customer.id';
  static const _nameKey = 'auth.customer.name';
  static const _phoneKey = 'auth.customer.phone';
  static const _roleKey = 'auth.customer.role';
  static const _tokenKey = 'auth.access_token';
  static const _expiresAtKey = 'auth.expires_at';

  final FlutterSecureStorage _storage;

  Future<void> save({
    required AppUser user,
    required String accessToken,
    required DateTime expiresAt,
  }) async {
    await _storage.write(key: _idKey, value: user.id);
    await _storage.write(key: _nameKey, value: user.name);
    await _storage.write(key: _phoneKey, value: user.phone);
    await _storage.write(key: _roleKey, value: user.role);
    await _storage.write(key: _tokenKey, value: accessToken);
    await _storage.write(
      key: _expiresAtKey,
      value: expiresAt.toUtc().toIso8601String(),
    );
  }

  Future<String?> readAccessToken() => _storage.read(key: _tokenKey);

  Future<AppUser?> readValidUser() async {
    final values = await Future.wait([
      _storage.read(key: _idKey),
      _storage.read(key: _nameKey),
      _storage.read(key: _phoneKey),
      _storage.read(key: _roleKey),
      _storage.read(key: _tokenKey),
      _storage.read(key: _expiresAtKey),
    ]);
    final id = values[0];
    final name = values[1];
    final phone = values[2];
    final role = values[3] ?? 'CUSTOMER';
    final token = values[4];
    final expiresAt = DateTime.tryParse(values[5] ?? '');
    if (id == null ||
        name == null ||
        phone == null ||
        token == null ||
        expiresAt == null ||
        !expiresAt.isAfter(DateTime.now().toUtc())) {
      await clear();
      return null;
    }
    return AppUser(id: id, name: name, phone: phone, role: role);
  }

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _idKey),
      _storage.delete(key: _nameKey),
      _storage.delete(key: _phoneKey),
      _storage.delete(key: _roleKey),
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _expiresAtKey),
    ]);
  }
}
