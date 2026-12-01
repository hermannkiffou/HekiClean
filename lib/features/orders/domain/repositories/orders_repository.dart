import '../entities/laundry_order.dart';
import '../entities/new_order_request.dart';
import '../entities/order_status.dart';
import '../entities/order_status_notification.dart';

abstract class OrdersRepository {
  Future<List<LaundryOrder>> getOrders();

  Future<LaundryOrder?> getOrderById(String id);

  Future<LaundryOrder> placeOrder(NewOrderRequest request);

  Future<List<LaundryOrder>> getAdminOrders();

  Future<LaundryOrder> updateOrderStatus(String id, OrderStatus status);

  /// Paiement effectué par le client (mobile money) sur sa commande.
  Future<LaundryOrder> recordPayment(String id, int amount, String method);

  Future<List<OrderStatusNotification>> getStatusUpdates(DateTime since);
}
