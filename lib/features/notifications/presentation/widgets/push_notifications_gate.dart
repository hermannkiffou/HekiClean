import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../providers/notification_providers.dart';
import '../providers/push_notification_providers.dart';

/// Branche les notifications push sur la session du client.
///
/// - à la connexion : demande l'autorisation puis enregistre le jeton FCM ;
/// - à la déconnexion : retire l'appareil du compte ;
/// - au premier plan : rafraîchit la cloche et le suivi des commandes ;
/// - à l'ouverture d'une notification : ouvre le suivi de la commande.
class PushNotificationsGate extends ConsumerStatefulWidget {
  const PushNotificationsGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushNotificationsGate> createState() =>
      _PushNotificationsGateState();
}

class _PushNotificationsGateState extends ConsumerState<PushNotificationsGate> {
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  bool _initialMessageHandled = false;
  String? _lastUserId;

  @override
  void initState() {
    super.initState();

    ref.listenManual<AppUser?>(authControllerProvider, (previous, next) {
      if (next != null) {
        _onSignedIn(next.id);
      } else if (previous != null) {
        _onSignedOut();
      }
    });

    final currentUser = ref.read(authControllerProvider);
    if (currentUser != null) _onSignedIn(currentUser.id);

    if (!ref.read(pushNotificationServiceProvider).canReceivePushNow) return;
    _foregroundSubscription = FirebaseMessaging.onMessage.listen(
      _onForegroundMessage,
    );
    _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _openFromData(message.data),
    );
  }

  @override
  void dispose() {
    _foregroundSubscription?.cancel();
    _openedSubscription?.cancel();
    super.dispose();
  }

  void _onSignedIn(String userId) {
    if (_lastUserId == userId) return;
    _lastUserId = userId;
    ref.read(pushNotificationServiceProvider).syncForUser(userId);
    _handleInitialMessage();
  }

  void _onSignedOut() {
    _lastUserId = null;
    ref.read(pushNotificationServiceProvider).unregisterCurrent();
  }

  void _onForegroundMessage(RemoteMessage message) {
    ref.invalidate(notificationsProvider);
    ref.invalidate(ordersProvider);
    // L'administrateur est prévenu des nouvelles commandes et des paiements
    // clients : on recharge ses listes pour alimenter la cloche.
    if (ref.read(authControllerProvider)?.isAdmin ?? false) {
      ref.invalidate(adminOrdersProvider);
      ref.invalidate(adminOrderEventsProvider);
    }
    // Boutique : statut client, nouvelles commandes et paiements admin.
    ref.invalidate(shopOrdersProvider);
    ref.invalidate(shopAdminOrdersProvider);
    ref.invalidate(shopClientEventsProvider);
    ref.invalidate(shopAdminEventsProvider);
  }

  Future<void> _handleInitialMessage() async {
    if (_initialMessageHandled) return;
    _initialMessageHandled = true;
    if (!ref.read(pushNotificationServiceProvider).canReceivePushNow) return;
    try {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      final data = message?.data;
      if (data == null || data.isEmpty) return;
      // Laisse le temps à l'écran de démarrage de terminer sa navigation.
      await Future<void>.delayed(const Duration(milliseconds: 400));
      _openFromData(data);
    } catch (_) {
      // Une notification initiale illisible ne doit pas bloquer l'application.
    }
  }

  void _openFromData(Map<String, dynamic> data) {
    final user = ref.read(authControllerProvider);
    if (!mounted || user == null) return;

    // Une nouvelle commande ou un paiement client concerne l'administrateur :
    // on ouvre sa liste et on déplie directement la commande concernée.
    final isAdmin = user.isAdmin;
    final type = data['type'];
    if (isAdmin && (type == 'new_order' || type == 'payment')) {
      final orderId = data['orderId'];
      appRouter.push(
        orderId is String && orderId.isNotEmpty
            ? '${AppRoutes.adminOrders}?focus=$orderId'
            : AppRoutes.adminOrders,
      );
      return;
    }
    if (isAdmin && (type == 'shop_new_order' || type == 'shop_payment')) {
      final orderId = data['orderId'];
      appRouter.push(
        orderId is String && orderId.isNotEmpty
            ? '${AppRoutes.adminShop}?focus=$orderId'
            : AppRoutes.adminShop,
      );
      return;
    }
    if (!isAdmin && (type == 'shop_order_status' || type == 'shop_payment')) {
      _openShopOrder(data['orderId']);
      return;
    }
    _openOrder(data['orderId']);
  }

  void _openOrder(Object? orderId) {
    if (orderId is! String || orderId.isEmpty) return;
    if (!mounted || ref.read(authControllerProvider) == null) return;
    appRouter.push(AppRoutes.tracking(orderId));
  }

  void _openShopOrder(Object? orderId) {
    if (orderId is! String || orderId.isEmpty) return;
    if (!mounted || ref.read(authControllerProvider) == null) return;
    appRouter.push(AppRoutes.shopTracking(orderId));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
