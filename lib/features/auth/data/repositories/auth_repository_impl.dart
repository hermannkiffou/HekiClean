import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/session_repository.dart';
import '../datasources/auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository, SessionRepository {
  const AuthRepositoryImpl(this._dataSource);

  final AuthDataSource _dataSource;

  @override
  Future<AppUser?> restoreSession() => _dataSource.restoreSession();

  @override
  Future<AppUser> signIn({required String phone, required String password}) =>
      _dataSource.signIn(phone: phone, password: password);

  @override
  Future<AppUser> signUp({
    required String name,
    required String phone,
    required String password,
  }) => _dataSource.signUp(name: name, phone: phone, password: password);

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Future<void> verifyPassword(String password) =>
      _dataSource.verifyPassword(password);
}
