import '../../../orders/domain/entities/order_status.dart';

/// Événement de l'historique d'une commande : transition d'étape ou paiement.
class AdminOrderHistoryEntry {
  const AdminOrderHistoryEntry({
    required this.id,
    required this.newStatus,
    required this.payment,
    required this.occurredAt,
    this.previousStatus,
    this.note,
  });

  final String id;
  final OrderStatus? previousStatus;
  final OrderStatus newStatus;

  /// Un paiement est consigné avec un statut inchangé.
  final bool payment;
  final String? note;
  final DateTime occurredAt;
}
