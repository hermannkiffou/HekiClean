import '../entities/admin_order_payment.dart';
import '../repositories/admin_repository.dart';

class GetOrderPayments {
  const GetOrderPayments(this._repository);
  final AdminRepository _repository;

  Future<List<AdminOrderPayment>> call(String orderId) =>
      _repository.getOrderPayments(orderId);
}
