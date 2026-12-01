import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<AppUser> signIn({required String phone, required String password});

  Future<AppUser> signUp({
    required String name,
    required String phone,
    required String password,
  });

  Future<void> signOut();

  Future<void> verifyPassword(String password);
}
