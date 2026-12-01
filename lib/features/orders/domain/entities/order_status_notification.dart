import 'order_status.dart';

/// Origine d'une notification : blanchisserie ou boutique.
enum NotificationSource { laundry, shop }

/// Nature d'une notification du centre de notifications.
enum OrderNotificationKind {
  /// Une étape de la commande a changé.
  status,

  /// Un paiement a été enregistré sur la commande.
  payment,

  /// Une nouvelle commande a été créée (notification administrateur).
  newOrder,
}

class OrderStatusNotification {
  const OrderStatusNotification({
    required this.id,
    required this.orderId,
    required this.status,
    required this.occurredAt,
    this.kind = OrderNotificationKind.status,
    this.note,
    this.customerName,
    this.totalXof,
    this.source = NotificationSource.laundry,
    this.shopStatus,
  });

  final String id;
  final String orderId;
  final OrderStatus status;
  final DateTime occurredAt;
  final OrderNotificationKind kind;

  /// Message complémentaire (ex. détail du paiement).
  final String? note;

  /// Client concerné (notification administrateur de nouvelle commande).
  final String? customerName;

  /// Montant total de la commande (notification administrateur).
  final int? totalXof;

  /// Blanchisserie ou boutique.
  final NotificationSource source;

  /// Statut brut de la commande boutique (issu du backend).
  final String? shopStatus;

  bool get isPayment => kind == OrderNotificationKind.payment;

  bool get isNewOrder => kind == OrderNotificationKind.newOrder;

  bool get isShop => source == NotificationSource.shop;
}
