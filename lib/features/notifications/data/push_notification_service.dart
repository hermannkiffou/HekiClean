import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../data/datasources/notification_devices_data_source.dart';

/// Exécuté par Android lorsque l'application est en arrière-plan ou fermée.
@pragma('vm:entry-point')
Future<void> hekiFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp();
}

/// État de l'enregistrement de l'appareil pour les notifications push.
enum PushRegistrationState {
  idle,
  initializing,
  firebaseUnavailable,
  permissionDenied,
  registering,
  active,
  error,
}

@immutable
class PushStatus {
  const PushStatus(this.state, {this.detail});

  final PushRegistrationState state;

  /// Jeton FCM lorsque l'état est [PushRegistrationState.active],
  /// message d'erreur technique sinon.
  final String? detail;

  bool get isActive => state == PushRegistrationState.active;
}

/// Gère l'initialisation Firebase et l'enregistrement du jeton FCM.
///
/// Les notifications push sont volontairement limitées à Android : sur les
/// autres plateformes le service reste inactif et l'application continue de
/// fonctionner normalement.
class PushNotificationService {
  PushNotificationService(this._dataSource);

  final NotificationDevicesDataSource _dataSource;

  static bool _firebaseReady = false;
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// État observable par l'interface (écran Profil) pour diagnostiquer
  /// pourquoi les notifications ne s'enregistrent pas.
  static final ValueNotifier<PushStatus> status = ValueNotifier(
    const PushStatus(PushRegistrationState.idle),
  );

  StreamSubscription<String>? _tokenSubscription;
  String? _registeredToken;
  String? _tokenOwnerUserId;
  String? _registeredUserId;

  /// Initialise Firebase avant le démarrage de l'application.
  static Future<void> initializeFirebase() async {
    if (!isSupported) return;
    status.value = const PushStatus(PushRegistrationState.initializing);
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(
        hekiFirebaseMessagingBackgroundHandler,
      );
      _firebaseReady = true;
      status.value = const PushStatus(PushRegistrationState.idle);
    } catch (error) {
      debugPrint('Firebase indisponible : $error');
      status.value = PushStatus(
        PushRegistrationState.firebaseUnavailable,
        detail: '$error',
      );
    }
  }

  static bool get canReceivePush => isSupported && _firebaseReady;

  bool get supportsPush => isSupported;

  /// Indique si Firebase est prêt sur cet appareil.
  bool get canReceivePushNow => canReceivePush;

  /// Associe l'appareil courant au client connecté.
  Future<void> syncForUser(String userId) async {
    _registeredUserId = userId;

    if (!canReceivePush) {
      status.value = PushStatus(
        PushRegistrationState.firebaseUnavailable,
        detail: status.value.detail ?? 'Firebase non initialisé',
      );
      return;
    }

    status.value = const PushStatus(PushRegistrationState.registering);
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        status.value = const PushStatus(PushRegistrationState.permissionDenied);
        return;
      }

      // Le jeton FCM classique reste la voie la plus fiable sur Android.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) {
        throw StateError('Jeton FCM indisponible');
      }
      await _registerToken(token);
    } catch (error) {
      debugPrint('Enregistrement push impossible : $error');
      status.value = PushStatus(PushRegistrationState.error, detail: '$error');
    }

    // ignore: deprecated_member_use
    _tokenSubscription ??= FirebaseMessaging.instance.onTokenRefresh.listen(
      _onTokenRefresh,
    );
  }

  /// Réessaie l'enregistrement après un changement de réglages Android.
  Future<void> retry() async {
    final userId = _registeredUserId;
    if (userId == null) return;
    await syncForUser(userId);
  }

  /// Retire l'appareil courant avant la déconnexion.
  Future<void> unregisterCurrent() async {
    final token = _registeredToken;
    _registeredUserId = null;
    _tokenOwnerUserId = null;
    _registeredToken = null;
    if (!canReceivePush) return;
    try {
      if (token != null && token.isNotEmpty) {
        // Nettoyage serveur au mieux : on ne bloque pas la déconnexion.
        await _dataSource.unregister(token).timeout(const Duration(seconds: 5));
      }
    } catch (error) {
      debugPrint('Désenregistrement push impossible : $error');
    }
    try {
      // Même si le serveur n'a pas répondu, l'appareil cesse de recevoir.
      // ignore: deprecated_member_use
      await FirebaseMessaging.instance.deleteToken();
    } catch (error) {
      debugPrint('Suppression du jeton FCM impossible : $error');
    }
  }

  Future<void> _onTokenRefresh(String token) async {
    if (_registeredUserId == null || token.isEmpty) return;
    try {
      await _registerToken(token);
    } catch (error) {
      debugPrint('Mise à jour du jeton push impossible : $error');
    }
  }

  Future<void> _registerToken(String token) async {
    final userId = _registeredUserId;
    if (userId == null) return;
    if (token == _registeredToken && userId == _tokenOwnerUserId) return;

    await _dataSource.register(token: token, platform: 'ANDROID');
    _registeredToken = token;
    _tokenOwnerUserId = userId;
    status.value = PushStatus(PushRegistrationState.active, detail: token);
  }

  void dispose() {
    _tokenSubscription?.cancel();
    _tokenSubscription = null;
  }
}
