import 'package:flutter_test/flutter_test.dart';
import 'package:heki_clean/core/error/app_exception.dart';
import 'package:heki_clean/features/auth/domain/entities/app_user.dart';
import 'package:heki_clean/features/auth/domain/repositories/auth_repository.dart';
import 'package:heki_clean/features/auth/domain/usecases/sign_in.dart';
import 'package:heki_clean/features/auth/domain/usecases/sign_up.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AppUser> signIn({
    required String phone,
    required String password,
  }) async => AppUser(id: '1', name: 'Test', phone: phone);

  @override
  Future<AppUser> signUp({
    required String name,
    required String phone,
    required String password,
  }) async => AppUser(id: '1', name: name, phone: phone);

  @override
  Future<void> signOut() async {}

  @override
  Future<void> verifyPassword(String password) async {}
}

void main() {
  final repository = _FakeAuthRepository();

  group('SignIn', () {
    test('refuse un numéro trop court', () {
      expect(
        () => SignIn(repository)(phone: '123', password: 'abcd'),
        throwsA(isA<AppException>()),
      );
    });

    test('refuse un mot de passe trop court', () {
      expect(
        () => SignIn(repository)(phone: '0700000000', password: 'ab'),
        throwsA(isA<AppException>()),
      );
    });

    test('accepte des identifiants valides', () async {
      final user = await SignIn(repository)(
        phone: '0700000000',
        password: 'abcd',
      );
      expect(user.phone, '0700000000');
    });
  });

  group('SignUp', () {
    test('exige un nom', () {
      expect(
        () => SignUp(repository)(
          name: '  ',
          phone: '0700000000',
          password: 'abcd',
        ),
        throwsA(isA<AppException>()),
      );
    });

    test('crée un utilisateur avec un nom valide', () async {
      final user = await SignUp(repository)(
        name: 'Awa Koné',
        phone: '0700000000',
        password: 'abcd',
      );
      expect(user.firstName, 'Awa');
    });
  });
}
