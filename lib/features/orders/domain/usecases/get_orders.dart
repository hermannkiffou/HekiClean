import '../entities/laundry_order.dart';
import '../repositories/orders_repository.dart';

class GetOrders {
  const GetOrders(this._repository);

  final OrdersRepository _repository;

  /// Commandes de la plus récente à la plus ancienne.
  Future<List<LaundryOrder>> call() async {
    final orders = await _repository.getOrders();
    final sorted = [...orders]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }
}
