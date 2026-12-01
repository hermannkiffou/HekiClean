import '../../../../core/error/app_exception.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignUp {
  const SignUp(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String name,
    required String phone,
    required String password,
  }) {
    if (name.trim().isEmpty) {
      throw const AppException('Veuillez saisir votre nom.');
    }
    if (phone.trim().length < 8) {
      throw const AppException('Numéro de téléphone invalide.');
    }
    if (password.length < 4) {
      throw const AppException(
        'Mot de passe trop court (4 caractères minimum).',
      );
    }
    return _repository.signUp(
      name: name.trim(),
      phone: phone.trim(),
      password: password,
    );
  }
}
