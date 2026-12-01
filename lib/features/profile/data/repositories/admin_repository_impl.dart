import '../../domain/entities/admin_customer.dart';
import '../../domain/entities/admin_payment.dart';
import '../../domain/entities/admin_laundry.dart';
import '../../domain/entities/admin_catalog_item.dart';
import '../../domain/entities/admin_order_history.dart';
import '../../domain/entities/admin_order_payment.dart';
import '../../../orders/domain/entities/order_status_notification.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_data_source.dart';

class AdminRepositoryImpl implements AdminRepository {
  const AdminRepositoryImpl(this._dataSource);

  final AdminDataSource _dataSource;

  @override
  Future<List<AdminCustomer>> getCustomers() => _dataSource.fetchCustomers();

  @override
  Future<List<AdminPayment>> getPayments() => _dataSource.fetchPayments();

  @override
  Future<List<AdminOrderPayment>> getOrderPayments(String orderId) =>
      _dataSource.fetchOrderPayments(orderId);

  @override
  Future<List<AdminOrderHistoryEntry>> getOrderHistory(String orderId) =>
      _dataSource.fetchOrderHistory(orderId);

  @override
  Future<List<OrderStatusNotification>> getOrderEvents(DateTime since) =>
      _dataSource.fetchOrderEvents(since);

  @override
  Future<void> recordPayment({
    required String orderId,
    required int amount,
    required String method,
  }) => _dataSource.recordPayment(
    orderId: orderId,
    amount: amount,
    method: method,
  );

  @override
  Future<List<AdminLaundry>> getLaundries() => _dataSource.fetchLaundries();

  @override
  Future<AdminLaundry> saveLaundry({
    String? id,
    required String name,
    String? contactName,
    required String phone,
    required String address,
    String? notes,
    required bool active,
  }) => _dataSource.saveLaundry(
    id: id,
    name: name,
    contactName: contactName,
    phone: phone,
    address: address,
    notes: notes,
    active: active,
  );

  @override
  Future<List<AdminCatalogCategory>> getCatalogCategories() =>
      _dataSource.fetchCatalogCategories();

  @override
  Future<List<AdminCatalogItem>> getCatalogItems() =>
      _dataSource.fetchCatalogItems();

  @override
  Future<AdminCatalogItem> saveCatalogItem({
    String? id,
    required String categoryId,
    required String code,
    required String name,
    String? description,
    String? iconKey,
    required int price,
    required bool active,
  }) => _dataSource.saveCatalogItem(
    id: id,
    categoryId: categoryId,
    code: code,
    name: name,
    description: description,
    iconKey: iconKey,
    price: price,
    active: active,
  );

  @override
  Future<void> assignOrderToLaundry({
    required String orderId,
    required String? laundryId,
  }) =>
      _dataSource.assignOrderToLaundry(orderId: orderId, laundryId: laundryId);
}
