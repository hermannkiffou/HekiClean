import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/app_user.dart';
import 'secure_session_store.dart';

abstract class AuthDataSource {
  Future<AppUser?> restoreSession();

  Future<AppUser> signIn({required String phone, required String password});

  Future<AppUser> signUp({
    required String name,
    required String phone,
    required String password,
  });

  Future<void> signOut();

  Future<void> verifyPassword(String password);
}

class AuthRemoteDataSource implements AuthDataSource {
  const AuthRemoteDataSource(this._apiClient, this._sessionStore);

  final ApiClient _apiClient;
  final SecureSessionStore _sessionStore;

  @override
  Future<AppUser?> restoreSession() => _sessionStore.readValidUser();

  @override
  Future<AppUser> signIn({required String phone, required String password}) =>
      _authenticate('/auth/login', {'phone': phone, 'password': password});

  @override
  Future<AppUser> signUp({
    required String name,
    required String phone,
    required String password,
  }) => _authenticate('/auth/register', {
    'name': name,
    'phone': phone,
    'password': password,
  });

  Future<AppUser> _authenticate(String path, Map<String, Object?> body) async {
    final response = await _apiClient.postJson(path, body: body);
    final id = response['id'];
    final name = response['name'];
    final phone = response['phone'];
    final role = response['role'];
    final accessToken = response['accessToken'];
    final expiresAtValue = response['expiresAt'];
    if (id is! String ||
        name is! String ||
        phone is! String ||
        accessToken is! String ||
        expiresAtValue is! String) {
      throw const AppException('Réponse d’authentification invalide.');
    }

    final expiresAt = DateTime.tryParse(expiresAtValue);
    if (expiresAt == null || !expiresAt.isAfter(DateTime.now().toUtc())) {
      throw const AppException('Le serveur a renvoyé une session invalide.');
    }
    final user = AppUser(
      id: id,
      name: name,
      phone: phone,
      role: role is String ? role : 'CUSTOMER',
    );
    await _sessionStore.save(
      user: user,
      accessToken: accessToken,
      expiresAt: expiresAt,
    );
    return user;
  }

  @override
  Future<void> signOut() async {
    try {
      await _apiClient.post('/auth/logout', authenticated: true);
    } on AppException {
      // Efface toujours la session locale, même hors connexion.
    } finally {
      await _sessionStore.clear();
    }
  }

  @override
  Future<void> verifyPassword(String password) async {
    final response = await _apiClient.postJson(
      '/auth/verify-password',
      authenticated: true,
      body: {'password': password},
    );
    if (response['verified'] != true) {
      throw const AppException('Mot de passe incorrect.');
    }
  }
}
