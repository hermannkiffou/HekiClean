import '../entities/app_user.dart';
import '../repositories/session_repository.dart';

class RestoreSession {
  const RestoreSession(this._repository);

  final SessionRepository _repository;

  Future<AppUser?> call() => _repository.restoreSession();
}
