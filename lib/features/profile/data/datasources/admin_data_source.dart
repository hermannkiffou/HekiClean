import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../orders/domain/entities/order_status.dart';
import '../../../orders/domain/entities/order_status_notification.dart';
import '../../domain/entities/admin_customer.dart';
import '../../domain/entities/admin_payment.dart';
import '../../domain/entities/admin_laundry.dart';
import '../../domain/entities/admin_catalog_item.dart';
import '../../domain/entities/admin_order_history.dart';
import '../../domain/entities/admin_order_payment.dart';

abstract class AdminDataSource {
  Future<List<AdminCustomer>> fetchCustomers();

  Future<List<AdminPayment>> fetchPayments();

  Future<List<AdminOrderPayment>> fetchOrderPayments(String orderId);

  Future<List<AdminOrderHistoryEntry>> fetchOrderHistory(String orderId);

  /// Événements récents de toutes les commandes (paiements des clients).
  Future<List<OrderStatusNotification>> fetchOrderEvents(DateTime since);

  Future<void> recordPayment({
    required String orderId,
    required int amount,
    required String method,
  });

  Future<List<AdminLaundry>> fetchLaundries();

  Future<AdminLaundry> saveLaundry({
    String? id,
    required String name,
    String? contactName,
    required String phone,
    required String address,
    String? notes,
    required bool active,
  });

  Future<List<AdminCatalogCategory>> fetchCatalogCategories();

  Future<List<AdminCatalogItem>> fetchCatalogItems();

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

class AdminRemoteDataSource implements AdminDataSource {
  const AdminRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<AdminCustomer>> fetchCustomers() async {
    final response = await _apiClient.getJson(
      '/admin/customers',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Liste des clients invalide.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return AdminCustomer(
            id: _string(json['id'], 'id'),
            name: _string(json['name'], 'name'),
            phone: _string(json['phone'], 'phone'),
            createdAt: _date(json['createdAt']),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<AdminPayment>> fetchPayments() async {
    final response = await _apiClient.getJson(
      '/admin/payments',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Liste des paiements invalide.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return AdminPayment(
            orderId: _string(json['orderId'], 'orderId'),
            customerName: json['customerName'] as String? ?? 'Client',
            customerPhone: json['customerPhone'] as String? ?? '',
            method: json['method'] as String?,
            total: _number(json['total'], 'total'),
            paidAmount: _number(json['paidAmount'], 'paidAmount'),
            balanceDue: _number(json['balanceDue'], 'balanceDue'),
            status: _string(json['status'], 'status'),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<AdminOrderPayment>> fetchOrderPayments(String orderId) async {
    final response = await _apiClient.getJson(
      '/admin/orders/$orderId/payments',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Liste des paiements de la commande invalide.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return AdminOrderPayment(
            id: _string(json['id'], 'id'),
            method: _string(json['method'], 'method'),
            status: _string(json['status'], 'status'),
            amount: _number(json['amountXof'], 'amountXof'),
            providerReference: json['providerReference'] as String?,
            createdAt: _date(json['createdAt']),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<AdminOrderHistoryEntry>> fetchOrderHistory(String orderId) async {
    final response = await _apiClient.getJson(
      '/admin/orders/$orderId/history',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Historique de la commande invalide.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return AdminOrderHistoryEntry(
            id: _string(json['id'], 'id'),
            previousStatus: _nullableOrderStatus(json['previousStatus']),
            newStatus: _orderStatus(json['newStatus']),
            payment: json['payment'] == true,
            note: json['note'] as String?,
            occurredAt: _date(json['occurredAt']),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<OrderStatusNotification>> fetchOrderEvents(DateTime since) async {
    final encodedSince = Uri.encodeQueryComponent(
      since.toUtc().toIso8601String(),
    );
    final response = await _apiClient.getJson(
      '/admin/orders/events?since=$encodedSince',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Événements de commande invalides.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return OrderStatusNotification(
            id: _string(json['id'], 'id'),
            orderId: _string(json['orderId'], 'orderId'),
            status: _orderStatus(json['status']),
            occurredAt: _date(json['occurredAt']),
            kind: json['kind'] == 'PAYMENT'
                ? OrderNotificationKind.payment
                : OrderNotificationKind.status,
            note: json['note'] as String?,
          );
        })
        .where((notification) => notification.isPayment)
        .toList(growable: false);
  }

  @override
  Future<void> recordPayment({
    required String orderId,
    required int amount,
    required String method,
  }) async {
    await _apiClient.postJson(
      '/admin/orders/$orderId/payments',
      authenticated: true,
      body: {'amount': amount, 'method': method},
    );
  }

  @override
  Future<List<AdminLaundry>> fetchLaundries() async {
    final response = await _apiClient.getJson(
      '/admin/laundries',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Liste des blanchisseries invalide.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return AdminLaundry(
            id: _string(json['id'], 'id'),
            name: _string(json['name'], 'name'),
            phone: _string(json['phone'], 'phone'),
            address: _string(json['address'], 'address'),
            contactName: json['contactName'] as String?,
            notes: json['notes'] as String?,
            active: json['active'] == true,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<AdminLaundry> saveLaundry({
    String? id,
    required String name,
    String? contactName,
    required String phone,
    required String address,
    String? notes,
    required bool active,
  }) async {
    final body = {
      'name': name,
      'contactName': contactName,
      'phone': phone,
      'address': address,
      'notes': notes,
      'active': active,
    };
    final response = id == null
        ? await _apiClient.postJson(
            '/admin/laundries',
            authenticated: true,
            body: body,
          )
        : await _apiClient.putJson(
            '/admin/laundries/$id',
            authenticated: true,
            body: body,
          );
    final json = _asJson(response);
    return AdminLaundry(
      id: _string(json['id'], 'id'),
      name: _string(json['name'], 'name'),
      phone: _string(json['phone'], 'phone'),
      address: _string(json['address'], 'address'),
      contactName: json['contactName'] as String?,
      notes: json['notes'] as String?,
      active: json['active'] == true,
    );
  }

  @override
  Future<List<AdminCatalogCategory>> fetchCatalogCategories() async {
    final response = await _apiClient.getJson(
      '/admin/catalog/categories',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Liste des catégories invalide.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return AdminCatalogCategory(
            id: _string(json['id'], 'id'),
            type: _string(json['type'], 'type'),
            name: _string(json['name'], 'name'),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<AdminCatalogItem>> fetchCatalogItems() async {
    final response = await _apiClient.getJson(
      '/admin/catalog/services',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Liste des articles invalide.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return AdminCatalogItem(
            id: _string(json['id'], 'id'),
            categoryId: _string(json['categoryId'], 'categoryId'),
            categoryType: _string(json['service'], 'service'),
            code: _string(json['code'], 'code'),
            name: _string(json['name'], 'name'),
            price: _number(json['price'], 'price'),
            active: json['active'] == true,
            description: json['description'] as String?,
            iconKey: json['iconKey'] as String?,
          );
        })
        .toList(growable: false);
  }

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
  }) async {
    final body = {
      'categoryId': categoryId,
      'code': code,
      'name': name,
      'description': description,
      'iconKey': iconKey,
      'price': price,
      'active': active,
    };
    final response = id == null
        ? await _apiClient.postJson(
            '/admin/catalog/services',
            authenticated: true,
            body: body,
          )
        : await _apiClient.putJson(
            '/admin/catalog/services/$id',
            authenticated: true,
            body: body,
          );
    final json = _asJson(response);
    return AdminCatalogItem(
      id: _string(json['id'], 'id'),
      categoryId: _string(json['categoryId'], 'categoryId'),
      categoryType: _string(json['service'], 'service'),
      code: _string(json['code'], 'code'),
      name: _string(json['name'], 'name'),
      price: _number(json['price'], 'price'),
      active: json['active'] == true,
      description: json['description'] as String?,
      iconKey: json['iconKey'] as String?,
    );
  }

  @override
  Future<void> assignOrderToLaundry({
    required String orderId,
    required String? laundryId,
  }) async {
    await _apiClient.patchJson(
      '/admin/orders/$orderId/laundry',
      authenticated: true,
      body: {'laundryId': laundryId},
    );
  }

  OrderStatus? _nullableOrderStatus(Object? value) {
    if (value is! String) return null;
    return _orderStatus(value);
  }

  OrderStatus _orderStatus(Object? value) => switch (value) {
    'PENDING' || 'SCHEDULED' || 'PICKUP_ASSIGNED' => OrderStatus.ramassagePrevu,
    'COLLECTED' => OrderStatus.collecte,
    'PROCESSING' => OrderStatus.enTraitement,
    'READY' => OrderStatus.pret,
    'DELIVERY_ASSIGNED' => OrderStatus.enLivraison,
    'DELIVERED' => OrderStatus.livre,
    _ => OrderStatus.ramassagePrevu,
  };

  Map<String, dynamic> _asJson(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw const AppException('Réponse de l’administration invalide.');
  }

  String _string(Object? value, String key) {
    if (value is String && value.isNotEmpty) return value;
    throw AppException('Champ "$key" invalide dans la réponse.');
  }

  int _number(Object? value, String key) {
    if (value is num) return value.toInt();
    throw AppException('Champ "$key" invalide dans la réponse.');
  }

  DateTime _date(Object? value) {
    if (value is String) return DateTime.parse(value).toLocal();
    throw const AppException('Date client invalide.');
  }
}
