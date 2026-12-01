import '../entities/admin_order_history.dart';
import '../repositories/admin_repository.dart';

class GetOrderHistory {
  const GetOrderHistory(this._repository);
  final AdminRepository _repository;

  Future<List<AdminOrderHistoryEntry>> call(String orderId) =>
      _repository.getOrderHistory(orderId);
}
