import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../domain/entities/shop_entities.dart';

abstract class ShopDataSource {
  Future<List<ShopProduct>> fetchProducts({bool admin = false});

  Future<ShopProduct> saveProduct({
    String? id,
    required String name,
    String? description,
    required String category,
    String? imageUrl,
    required int price,
    required int stock,
    required bool active,
  });

  Future<ShopOrder> placeOrder({
    required List<ShopCartLine> lines,
    required String addressLabel,
    required String addressDetails,
    required String paymentMethod,
  });

  Future<List<ShopOrder>> fetchOrders({bool admin = false});

  Future<ShopOrder> fetchOrder(String id);

  Future<ShopOrder> pay(
    String id,
    int amount,
    String method, {
    bool admin = false,
  });

  Future<List<ShopEvent>> fetchEvents(DateTime since, {bool admin = false});

  Future<List<ShopEvent>> fetchHistory(String orderId);

  Future<ShopOrder> changeStatus(String id, ShopOrderStatus status);
}

class ShopRemoteDataSource implements ShopDataSource {
  const ShopRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ShopProduct>> fetchProducts({bool admin = false}) async {
    final response = await _apiClient.getJson(
      admin ? '/admin/shop/products' : '/shop/products',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Liste des produits invalide.');
    }
    return response
        .whereType<Map<String, dynamic>>()
        .map(_productFromJson)
        .toList(growable: false);
  }

  @override
  Future<ShopProduct> saveProduct({
    String? id,
    required String name,
    String? description,
    required String category,
    String? imageUrl,
    required int price,
    required int stock,
    required bool active,
  }) async {
    final response = await _apiClient.postJson(
      '/admin/shop/products',
      authenticated: true,
      body: {
        'id': ?id,
        'name': name,
        'description': description,
        'category': category,
        'imageUrl': imageUrl,
        'priceXof': price,
        'stock': stock,
        'active': active,
      },
    );
    return _productFromJson(response);
  }

  @override
  Future<ShopOrder> placeOrder({
    required List<ShopCartLine> lines,
    required String addressLabel,
    required String addressDetails,
    required String paymentMethod,
  }) async {
    final response = await _apiClient.postJson(
      '/shop/orders',
      authenticated: true,
      body: {
        'lines': [
          for (final line in lines)
            {'productId': line.product.id, 'quantity': line.quantity},
        ],
        'addressLabel': addressLabel,
        'addressDetails': addressDetails,
        'paymentMethod': paymentMethod,
      },
    );
    return _orderFromJson(response);
  }

  @override
  Future<List<ShopOrder>> fetchOrders({bool admin = false}) async {
    final response = await _apiClient.getJson(
      admin ? '/admin/shop/orders' : '/shop/orders',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Liste des commandes boutique invalide.');
    }
    return response
        .whereType<Map<String, dynamic>>()
        .map(_orderFromJson)
        .toList(growable: false);
  }

  @override
  Future<ShopOrder> fetchOrder(String id) async {
    final response = await _apiClient.getJson(
      '/shop/orders/$id',
      authenticated: true,
    );
    if (response is! Map<String, dynamic>) {
      throw const AppException('Commande boutique invalide.');
    }
    return _orderFromJson(response);
  }

  @override
  Future<ShopOrder> pay(
    String id,
    int amount,
    String method, {
    bool admin = false,
  }) async {
    final response = await _apiClient.postJson(
      admin ? '/admin/shop/orders/$id/payments' : '/shop/orders/$id/payments',
      authenticated: true,
      body: {'amount': amount, 'method': method},
    );
    return _orderFromJson(response);
  }

  @override
  Future<List<ShopEvent>> fetchEvents(
    DateTime since, {
    bool admin = false,
  }) async {
    final path = admin
        ? '/admin/shop/orders/events'
        : '/shop/orders/status-updates';
    final encoded = Uri.encodeQueryComponent(since.toUtc().toIso8601String());
    final response = await _apiClient.getJson(
      '$path?since=$encoded',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Historique boutique invalide.');
    }
    return response
        .whereType<Map<String, dynamic>>()
        .map(_eventFromJson)
        .toList(growable: false);
  }

  @override
  Future<List<ShopEvent>> fetchHistory(String orderId) async {
    final response = await _apiClient.getJson(
      '/admin/shop/orders/$orderId/history',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException('Historique de commande invalide.');
    }
    return response
        .whereType<Map<String, dynamic>>()
        .map(_eventFromJson)
        .toList(growable: false);
  }

  @override
  Future<ShopOrder> changeStatus(String id, ShopOrderStatus status) async =>
      _orderFromJson(
        await _apiClient.patchJson(
          '/admin/shop/orders/$id/status',
          authenticated: true,
          body: {'status': status.backendName},
        ),
      );

  ShopProduct _productFromJson(Map<String, dynamic> json) => ShopProduct(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    description: json['description'] as String?,
    category: json['category'] as String? ?? 'Divers',
    imageUrl: json['imageUrl'] as String?,
    price: _int(json['priceXof']),
    stock: _int(json['stock']),
    active: json['active'] != false,
  );

  ShopEvent _eventFromJson(Map<String, dynamic> json) => ShopEvent(
    id: json['id'] as String? ?? '',
    orderId: json['orderId'] as String? ?? '',
    status: json['status'] as String? ?? '',
    kind: json['kind'] as String? ?? 'STATUS',
    occurredAt:
        DateTime.tryParse(json['occurredAt'] as String? ?? '')?.toLocal() ??
        DateTime.now(),
    note: json['note'] as String?,
  );

  ShopOrder _orderFromJson(Map<String, dynamic> json) {
    final lines = (json['lines'] as List?) ?? const [];
    return ShopOrder(
      id: json['id'] as String,
      customerId: json['customerId'] as String?,
      customerName: json['customerName'] as String?,
      status: ShopOrderStatus.fromBackend(json['status'] as String?),
      addressLabel: json['addressLabel'] as String? ?? '',
      addressDetails: json['addressDetails'] as String? ?? '',
      subtotal: _int(json['subtotalXof']),
      logisticsFee: _int(json['logisticsFeeXof']),
      total: _int(json['totalXof']),
      paidAmount: _int(json['paidAmount']),
      balanceDue: json['balanceDue'] is num
          ? (json['balanceDue'] as num).toInt()
          : null,
      paymentMethod: json['paymentMethod'] as String? ?? 'MOBILE_MONEY',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      lines: lines
          .whereType<Map<String, dynamic>>()
          .map(
            (line) => ShopOrderLine(
              productId: line['productId'] as String?,
              name: line['name'] as String? ?? 'Article',
              unitPrice: _int(line['unitPriceXof']),
              quantity: _int(line['quantity']),
              total: _int(line['totalXof']),
            ),
          )
          .toList(growable: false),
    );
  }

  int _int(Object? value) => value is num ? value.toInt() : 0;
}
