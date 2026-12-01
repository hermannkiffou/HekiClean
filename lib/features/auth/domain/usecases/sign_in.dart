import '../../../../core/error/app_exception.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String phone, required String password}) {
    if (phone.trim().length < 8) {
      throw const AppException('Numéro de téléphone invalide.');
    }
    if (password.length < 4) {
      throw const AppException(
        'Mot de passe trop court (4 caractères minimum).',
      );
    }
    return _repository.signIn(phone: phone.trim(), password: password);
  }
}
