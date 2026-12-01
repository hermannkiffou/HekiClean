import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_providers.dart';
import '../../data/datasources/auth_data_source.dart';
import '../../data/datasources/secure_session_store.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../../notifications/presentation/providers/push_notification_providers.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/session_repository.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/restore_session.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up.dart';
import '../../domain/usecases/verify_password.dart';

// --- Injection de dépendances -------------------------------------------

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final secureSessionStoreProvider = Provider<SecureSessionStore>(
  (ref) => SecureSessionStore(ref.watch(secureStorageProvider)),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    client: ref.watch(httpClientProvider),
    readAccessToken: () =>
        ref.read(secureSessionStoreProvider).readAccessToken(),
    baseUrl: apiBaseUrl,
  ),
);

final authDataSourceProvider = Provider<AuthDataSource>(
  (ref) => AuthRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(secureSessionStoreProvider),
  ),
);

final authRepositoryImplProvider = Provider<AuthRepositoryImpl>(
  (ref) => AuthRepositoryImpl(ref.watch(authDataSourceProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(authRepositoryImplProvider),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => ref.watch(authRepositoryImplProvider),
);

final signInProvider = Provider(
  (ref) => SignIn(ref.watch(authRepositoryProvider)),
);
final signUpProvider = Provider(
  (ref) => SignUp(ref.watch(authRepositoryProvider)),
);
final signOutProvider = Provider(
  (ref) => SignOut(ref.watch(authRepositoryProvider)),
);
final restoreSessionProvider = Provider(
  (ref) => RestoreSession(ref.watch(sessionRepositoryProvider)),
);
final verifyPasswordProvider = Provider(
  (ref) => VerifyPassword(ref.watch(authRepositoryProvider)),
);

// --- État ---------------------------------------------------------------

/// Utilisateur connecté (null si déconnecté).
class AuthController extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  Future<void> signIn({required String phone, required String password}) async {
    state = await ref.read(signInProvider)(phone: phone, password: password);
  }

  Future<AppUser?> restoreSession() async {
    try {
      state = await ref.read(restoreSessionProvider)();
    } catch (_) {
      state = null;
    }
    return state;
  }

  Future<void> signUp({
    required String name,
    required String phone,
    required String password,
  }) async {
    state = await ref.read(signUpProvider)(
      name: name,
      phone: phone,
      password: password,
    );
  }

  Future<void> signOut() async {
    // Retire l'appareil du compte avant que la session ne soit effacée.
    await ref.read(pushNotificationServiceProvider).unregisterCurrent();
    await ref.read(signOutProvider)();
    state = null;
  }
}

final authControllerProvider = NotifierProvider<AuthController, AppUser?>(
  AuthController.new,
);
