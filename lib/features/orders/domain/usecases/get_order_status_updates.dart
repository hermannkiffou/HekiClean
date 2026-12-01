import '../entities/order_status_notification.dart';
import '../repositories/orders_repository.dart';

class GetOrderStatusUpdates {
  const GetOrderStatusUpdates(this._repository);
  final OrdersRepository _repository;

  Future<List<OrderStatusNotification>> call(DateTime since) =>
      _repository.getStatusUpdates(since);
}
