import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../orders/domain/entities/order_status.dart';
import '../../../orders/domain/entities/order_status_notification.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../profile/presentation/providers/admin_providers.dart';
import '../../../shop/presentation/providers/shop_providers.dart';

/// Notifications du client : l'historique des étapes de ses commandes.
///
/// Chaque étape validée par l'administration ajoute une ligne dans
/// `/orders/status-updates`. On relit cet historique régulièrement pour
/// alimenter la cloche, le badge et le centre de notifications.
final notificationsProvider = FutureProvider<List<OrderStatusNotification>>((
  ref,
) {
  final user = ref.watch(authControllerProvider);
  if (user == null) return Future.value(const <OrderStatusNotification>[]);

  final timer = Timer.periodic(
    const Duration(seconds: 20),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);

  final since = DateTime.now().toUtc().subtract(const Duration(days: 365));
  return ref.watch(getOrderStatusUpdatesProvider)(since).then((list) {
    return [...list]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  });
});

/// Paiements reçus par l'administration sur l'ensemble des commandes.
///
/// L'événement est consigné dans l'historique de la commande : on relit cet
/// historique pour faire apparaître, dans le centre de notifications admin,
/// les paiements effectués par les clients eux-mêmes.
final adminOrderEventsProvider = FutureProvider<List<OrderStatusNotification>>((
  ref,
) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  final since = DateTime.now().toUtc().subtract(const Duration(days: 365));
  return ref.watch(getAdminOrderEventsProvider)(since);
});

/// Nouvelles commandes vues par l'administrateur.
///
/// Les commandes sont déjà chargées pour le volet admin : on en dérive une
/// notification par commande, avec la date de création comme événement.
/// Les paiements effectués par les clients y sont ajoutés.
final adminNotificationsProvider =
    FutureProvider<List<OrderStatusNotification>>((ref) async {
      final orders = await ref.watch(adminOrdersProvider.future);
      var payments = const <OrderStatusNotification>[];
      try {
        payments = await ref.watch(adminOrderEventsProvider.future);
      } catch (_) {
        // Un historique indisponible ne doit pas masquer les commandes.
      }
      final list = [
        for (final order in orders)
          OrderStatusNotification(
            id: 'admin-order-${order.id}',
            orderId: order.id,
            status: order.status,
            occurredAt: order.createdAt,
            kind: OrderNotificationKind.newOrder,
            customerName: order.customerName,
            totalXof: order.total,
          ),
        for (final event in payments)
          OrderStatusNotification(
            id: 'admin-payment-${event.id}',
            orderId: event.orderId,
            status: event.status,
            occurredAt: event.occurredAt,
            kind: OrderNotificationKind.payment,
            note: event.note,
          ),
      ];
      list.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
      return list;
    });

/// Étapes et paiements des commandes boutique du client.
final shopNotificationsProvider = FutureProvider<List<OrderStatusNotification>>(
  (ref) async {
    final events = await ref.watch(shopClientEventsProvider.future);
    return events
        .map(
          (event) => OrderStatusNotification(
            id: 'shop-event-${event.id}',
            orderId: event.orderId,
            status: OrderStatus.pret,
            occurredAt: event.occurredAt,
            kind: event.isPayment
                ? OrderNotificationKind.payment
                : OrderNotificationKind.status,
            note: event.note,
            source: NotificationSource.shop,
            shopStatus: event.status,
          ),
        )
        .toList(growable: false);
  },
);

/// Nouvelles commandes boutique et paiements reçus, côté administrateur.
final shopAdminNotificationsProvider =
    FutureProvider<List<OrderStatusNotification>>((ref) async {
      final orders = await ref.watch(shopAdminOrdersProvider.future);
      var payments = const <OrderStatusNotification>[];
      try {
        final events = await ref.watch(shopAdminEventsProvider.future);
        payments = events
            .where((event) => event.isPayment)
            .map(
              (event) => OrderStatusNotification(
                id: 'shop-admin-payment-${event.id}',
                orderId: event.orderId,
                status: OrderStatus.pret,
                occurredAt: event.occurredAt,
                kind: OrderNotificationKind.payment,
                note: event.note,
                source: NotificationSource.shop,
                shopStatus: event.status,
              ),
            )
            .toList(growable: false);
      } catch (_) {
        // Un historique indisponible ne doit pas masquer les commandes.
      }
      final list = [
        for (final order in orders)
          OrderStatusNotification(
            id: 'shop-admin-order-${order.id}',
            orderId: order.id,
            status: OrderStatus.pret,
            occurredAt: order.createdAt,
            kind: OrderNotificationKind.newOrder,
            customerName: order.customerName,
            totalXof: order.total,
            source: NotificationSource.shop,
            shopStatus: order.status.backendName,
          ),
        ...payments,
      ]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
      return list;
    });

/// Notifications du compte connecté : client ou administrateur.
///
/// Les deux modules (blanchisserie et boutique) alimentent la même cloche.
final currentNotificationsProvider =
    FutureProvider<List<OrderStatusNotification>>((ref) async {
      final user = ref.watch(authControllerProvider);
      if (user == null) return const <OrderStatusNotification>[];

      final laundry = user.isAdmin
          ? await ref.watch(adminNotificationsProvider.future)
          : await ref.watch(notificationsProvider.future);
      var shop = const <OrderStatusNotification>[];
      try {
        shop = user.isAdmin
            ? await ref.watch(shopAdminNotificationsProvider.future)
            : await ref.watch(shopNotificationsProvider.future);
      } catch (_) {
        // La boutique ne doit pas bloquer les notifications de blanchisserie.
      }
      return [...laundry, ...shop]
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    });

/// Instant jusqu'auquel les notifications ont été lues (par compte).
///
/// La date est conservée dans le stockage sécurisé pour que le badge ne
/// réapparaisse pas à chaque redémarrage de l'application.
class NotificationReadController extends Notifier<DateTime> {
  static const _storage = FlutterSecureStorage();
  static const _keyPrefix = 'heki_notifications_read_at_';

  int _generation = 0;
  bool _userAction = false;

  @override
  DateTime build() {
    final userId = ref.watch(authControllerProvider)?.id;
    final generation = ++_generation;
    _userAction = false;
    _restore(userId, generation);
    return DateTime.now();
  }

  Future<void> _restore(String? userId, int generation) async {
    if (userId == null) return;
    try {
      final raw = await _storage.read(key: '$_keyPrefix$userId');
      final parsed = raw == null ? null : DateTime.tryParse(raw)?.toLocal();
      if (parsed == null || generation != _generation || _userAction) return;
      state = parsed;
    } catch (_) {
      // Stockage indisponible : on garde la date courante.
    }
  }

  /// Marque comme lus tous les événements jusqu'à [upTo].
  Future<void> markReadUpTo(DateTime upTo) async {
    if (!upTo.isAfter(state)) return;
    _userAction = true;
    state = upTo;
    await _persist();
  }

  /// Marque tout l'historique comme lu.
  Future<void> markAllRead() async {
    _userAction = true;
    final notifications = ref.read(currentNotificationsProvider).valueOrNull;
    final newest = notifications == null || notifications.isEmpty
        ? null
        : notifications.first.occurredAt;
    final now = DateTime.now();
    state = newest != null && newest.isAfter(now) ? newest : now;
    await _persist();
  }

  Future<void> _persist() async {
    final userId = ref.read(authControllerProvider)?.id;
    if (userId == null) return;
    try {
      await _storage.write(
        key: '$_keyPrefix$userId',
        value: state.toUtc().toIso8601String(),
      );
    } catch (_) {
      // La lecture reste valable pour la session en cours.
    }
  }
}

final notificationReadProvider =
    NotifierProvider<NotificationReadController, DateTime>(
      NotificationReadController.new,
    );

/// Nombre de notifications postérieures à la dernière lecture.
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final lastRead = ref.watch(notificationReadProvider);
  final notifications = ref.watch(currentNotificationsProvider).valueOrNull;
  if (notifications == null) return 0;
  return notifications
      .where((notification) => notification.occurredAt.isAfter(lastRead))
      .length;
});
