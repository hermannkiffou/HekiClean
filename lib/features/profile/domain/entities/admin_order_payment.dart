/// Paiement individuel enregistré sur une commande.
class AdminOrderPayment {
  const AdminOrderPayment({
    required this.id,
    required this.method,
    required this.status,
    required this.amount,
    required this.createdAt,
    this.providerReference,
  });

  final String id;

  /// `CASH` ou `MOBILE_MONEY`.
  final String method;

  /// `SUCCEEDED`, `PENDING`, `FAILED`…
  final String status;
  final int amount;
  final String? providerReference;
  final DateTime createdAt;
}
