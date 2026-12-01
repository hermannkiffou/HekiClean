import '../../domain/entities/laundry_order.dart';
import '../../domain/entities/new_order_request.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/order_status_notification.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_data_source.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._dataSource);

  final OrdersDataSource _dataSource;

  @override
  Future<List<LaundryOrder>> getOrders() => _dataSource.fetchOrders();

  @override
  Future<LaundryOrder?> getOrderById(String id) => _dataSource.fetchOrder(id);

  @override
  Future<LaundryOrder> placeOrder(NewOrderRequest request) =>
      _dataSource.createOrder(request);

  @override
  Future<List<LaundryOrder>> getAdminOrders() => _dataSource.fetchAdminOrders();

  @override
  Future<LaundryOrder> updateOrderStatus(String id, OrderStatus status) =>
      _dataSource.updateOrderStatus(id, status);

  @override
  Future<LaundryOrder> recordPayment(String id, int amount, String method) =>
      _dataSource.recordPayment(id, amount, method);

  @override
  Future<List<OrderStatusNotification>> getStatusUpdates(DateTime since) =>
      _dataSource.fetchStatusUpdates(since);
}
