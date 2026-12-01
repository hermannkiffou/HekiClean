import '../entities/laundry_order.dart';
import '../entities/order_status.dart';
import '../repositories/orders_repository.dart';

class UpdateOrderStatus {
  const UpdateOrderStatus(this._repository);

  final OrdersRepository _repository;

  Future<LaundryOrder> call(String id, OrderStatus status) =>
      _repository.updateOrderStatus(id, status);
}
