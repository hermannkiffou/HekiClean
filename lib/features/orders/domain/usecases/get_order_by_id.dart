import '../entities/laundry_order.dart';
import '../repositories/orders_repository.dart';

class GetOrderById {
  const GetOrderById(this._repository);

  final OrdersRepository _repository;

  Future<LaundryOrder?> call(String id) => _repository.getOrderById(id);
}
