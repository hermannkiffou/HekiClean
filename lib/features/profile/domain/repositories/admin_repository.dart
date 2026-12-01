import '../entities/admin_customer.dart';
import '../entities/admin_payment.dart';
import '../entities/admin_laundry.dart';
import '../entities/admin_catalog_item.dart';
import '../entities/admin_order_history.dart';
import '../entities/admin_order_payment.dart';
import '../../../orders/domain/entities/order_status_notification.dart';

abstract class AdminRepository {
  Future<List<AdminCustomer>> getCustomers();

  Future<List<AdminPayment>> getPayments();

  Future<List<AdminOrderPayment>> getOrderPayments(String orderId);

  Future<List<AdminOrderHistoryEntry>> getOrderHistory(String orderId);

  Future<List<OrderStatusNotification>> getOrderEvents(DateTime since);

  Future<void> recordPayment({
    required String orderId,
    required int amount,
    required String method,
  });

  Future<List<AdminLaundry>> getLaundries();

  Future<AdminLaundry> saveLaundry({
    String? id,
    required String name,
    String? contactName,
    required String phone,
    required String address,
    String? notes,
    required bool active,
  });

  Future<List<AdminCatalogCategory>> getCatalogCategories();

  Future<List<AdminCatalogItem>> getCatalogItems();

  Future<AdminCatalogItem> saveCatalogItem({
    String? id,
    required String categoryId,
    required String code,
    required String name,
    String? description,
    String? iconKey,
    required int price,
    required bool active,
  });

  Future<void> assignOrderToLaundry({
    required String orderId,
    required String? laundryId,
  });
}
