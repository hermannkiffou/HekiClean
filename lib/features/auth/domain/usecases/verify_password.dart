import '../../../../core/error/app_exception.dart';
import '../repositories/auth_repository.dart';

class VerifyPassword {
  const VerifyPassword(this._repository);

  final AuthRepository _repository;

  Future<void> call(String password) {
    if (password.isEmpty) {
      throw const AppException('Saisissez votre mot de passe.');
    }
    return _repository.verifyPassword(password);
  }
}
