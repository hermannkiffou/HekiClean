import '../entities/laundry_order.dart';
import '../repositories/orders_repository.dart';

class GetAdminOrders {
  const GetAdminOrders(this._repository);

  final OrdersRepository _repository;

  Future<List<LaundryOrder>> call() => _repository.getAdminOrders();
}
