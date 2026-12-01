import '../entities/laundry_order.dart';
import '../repositories/orders_repository.dart';

/// Paiement effectué par le client depuis le détail de sa commande.
class RecordOrderPayment {
  const RecordOrderPayment(this._repository);

  final OrdersRepository _repository;

  Future<LaundryOrder> call({
    required String orderId,
    required int amount,
    String method = 'MOBILE_MONEY',
  }) => _repository.recordPayment(orderId, amount, method);
}
