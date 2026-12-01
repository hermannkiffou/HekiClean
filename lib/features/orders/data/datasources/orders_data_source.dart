import '../../../cart/domain/entities/cart.dart';
import '../../../catalog/domain/entities/clothing_item.dart';
import '../../../catalog/domain/entities/service_category.dart';
import '../../../checkout/domain/entities/address.dart';
import '../../../checkout/domain/entities/payment_method.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/entities/laundry_order.dart';
import '../../domain/entities/new_order_request.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/order_status_notification.dart';

abstract class OrdersDataSource {
  Future<List<LaundryOrder>> fetchOrders();

  Future<LaundryOrder?> fetchOrder(String id);

  Future<LaundryOrder> createOrder(NewOrderRequest request);

  Future<List<LaundryOrder>> fetchAdminOrders();

  Future<LaundryOrder> updateOrderStatus(String id, OrderStatus status);

  /// Paie une partie (ou la totalité) du solde restant, côté client.
  Future<LaundryOrder> recordPayment(String id, int amount, String method);

  Future<List<OrderStatusNotification>> fetchStatusUpdates(DateTime since);
}

class OrdersRemoteDataSource implements OrdersDataSource {
  const OrdersRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<LaundryOrder>> fetchOrders() async {
    final response = await _apiClient.getJson('/orders', authenticated: true);
    if (response is! List) {
      throw const AppException(
        'Réponse inattendue du serveur pour les commandes.',
      );
    }
    return response
        .map((entry) => _orderFromJson(_asJson(entry)))
        .toList(growable: false);
  }

  @override
  Future<LaundryOrder?> fetchOrder(String id) async {
    final response = await _apiClient.getJson(
      '/orders/$id',
      authenticated: true,
    );
    if (response == null) return null;
    return _orderFromJson(_asJson(response));
  }

  @override
  Future<LaundryOrder> createOrder(NewOrderRequest request) async {
    final response = await _apiClient.postJson(
      '/orders',
      authenticated: true,
      body: {
        'lines': [
          for (final line in request.lines)
            {'serviceId': line.item.id, 'quantity': line.quantity},
        ],
        'addressId': request.address.id,
        'addressLabel': request.address.label,
        'addressDetails': request.address.details,
        'pickupStartAt': _slotBoundary(
          request.pickupDate,
          request.pickupSlot,
          first: true,
        ),
        'pickupEndAt': _slotBoundary(
          request.pickupDate,
          request.pickupSlot,
          first: false,
        ),
        'deliveryStartAt': _slotBoundary(
          request.deliveryDate,
          request.deliverySlot,
          first: true,
        ),
        'deliveryEndAt': _slotBoundary(
          request.deliveryDate,
          request.deliverySlot,
          first: false,
        ),
        'paymentMethod': request.payment.kind == PaymentKind.cash
            ? 'CASH'
            : 'MOBILE_MONEY',
      },
    );
    return _orderFromJson(response);
  }

  @override
  Future<List<LaundryOrder>> fetchAdminOrders() async {
    final response = await _apiClient.getJson(
      '/admin/orders',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException(
        'Réponse inattendue du serveur pour les commandes.',
      );
    }
    return response
        .map((entry) => _orderFromJson(_asJson(entry)))
        .toList(growable: false);
  }

  @override
  Future<LaundryOrder> updateOrderStatus(String id, OrderStatus status) async {
    final response = await _apiClient.patchJson(
      '/admin/orders/$id/status',
      authenticated: true,
      body: {'status': _backendStatus(status)},
    );
    return _orderFromJson(response);
  }

  @override
  Future<LaundryOrder> recordPayment(
    String id,
    int amount,
    String method,
  ) async {
    final response = await _apiClient.postJson(
      '/orders/$id/payments',
      authenticated: true,
      body: {'amount': amount, 'method': method},
    );
    return _orderFromJson(response);
  }

  @override
  Future<List<OrderStatusNotification>> fetchStatusUpdates(
    DateTime since,
  ) async {
    final encodedSince = Uri.encodeQueryComponent(
      since.toUtc().toIso8601String(),
    );
    final response = await _apiClient.getJson(
      '/orders/status-updates?since=$encodedSince',
      authenticated: true,
    );
    if (response is! List) {
      throw const AppException(
        'Réponse inattendue pour les notifications de commande.',
      );
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return OrderStatusNotification(
            id: _string(json['id'], 'id'),
            orderId: _string(json['orderId'], 'orderId'),
            status: _orderStatus(json['status']),
            occurredAt: _dateTime(json['occurredAt']),
            kind: json['kind'] == 'PAYMENT'
                ? OrderNotificationKind.payment
                : OrderNotificationKind.status,
            note: json['note'] as String?,
          );
        })
        .toList(growable: false);
  }

  LaundryOrder _orderFromJson(Map<String, dynamic> json) {
    final pickupAddress = _asJson(json['pickupAddress']);
    final pickupStart = _dateTime(json['pickupStartAt']);
    final pickupEnd = _dateTime(json['pickupEndAt']);
    final deliveryStart = _dateTime(json['deliveryStartAt']);
    final deliveryEnd = _dateTime(json['deliveryEndAt']);
    final rawLines = json['lines'];
    if (rawLines is! List) {
      throw const AppException(
        'Articles de commande invalides dans la réponse serveur.',
      );
    }
    return LaundryOrder(
      id: _string(json['id'], 'id'),
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      laundryId: json['laundryId'] as String?,
      laundryName: json['laundryName'] as String?,
      lines: rawLines
          .map((entry) {
            final line = _asJson(entry);
            final unitPrice = line['unitPrice'];
            final quantity = line['quantity'];
            if (unitPrice is! num || quantity is! num) {
              throw const AppException(
                'Montant d’article invalide dans la commande.',
              );
            }
            return CartLine(
              item: ClothingItem(
                id: _string(line['serviceId'] ?? line['id'], 'serviceId'),
                name: _string(line['name'], 'name'),
                service: ServiceType.lavage,
                price: unitPrice.toInt(),
                iconKey: 'shirt',
              ),
              quantity: quantity.toInt(),
            );
          })
          .toList(growable: false),
      status: _orderStatus(json['status']),
      pickupDate: DateTime(
        pickupStart.year,
        pickupStart.month,
        pickupStart.day,
      ),
      pickupSlot: _slotLabel(pickupStart, pickupEnd),
      deliveryDate: DateTime(
        deliveryStart.year,
        deliveryStart.month,
        deliveryStart.day,
      ),
      deliverySlot: _slotLabel(deliveryStart, deliveryEnd),
      address: Address(
        id: '',
        label: _string(pickupAddress['label'], 'address.label'),
        details: _string(pickupAddress['details'], 'address.details'),
      ),
      createdAt: _dateTime(json['createdAt']),
      logisticsFee: _number(json['logisticsFee'], 'logisticsFee'),
      paymentLabel: json['paymentMethod'] == 'CASH'
          ? 'Espèces'
          : 'Mobile Money',
      paymentStatus: json['paymentStatus'] as String? ?? 'UNPAID',
      paidAmount: json['paidAmount'] is num
          ? (json['paidAmount'] as num).toInt()
          : 0,
      balanceDue: json['balanceDue'] is num
          ? (json['balanceDue'] as num).toInt()
          : null,
    );
  }

  String _slotBoundary(DateTime date, String slot, {required bool first}) {
    final match = RegExp(r'^(\d{1,2})h\s*-\s*(\d{1,2})h$').firstMatch(slot);
    if (match == null) {
      throw const AppException('Le créneau choisi est invalide.');
    }
    final hour = int.parse(match.group(first ? 1 : 2)!);
    return DateTime(
      date.year,
      date.month,
      date.day,
      hour,
    ).toUtc().toIso8601String();
  }

  DateTime _dateTime(Object? value) {
    if (value is String) return DateTime.parse(value).toLocal();
    throw const AppException('Date invalide dans la réponse serveur.');
  }

  String _slotLabel(DateTime start, DateTime end) {
    final startLabel = start.hour.toString().padLeft(2, '0');
    final endLabel = end.hour.toString().padLeft(2, '0');
    return '${startLabel}h - ${endLabel}h';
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

  String _backendStatus(OrderStatus status) => switch (status) {
    OrderStatus.ramassagePrevu => 'SCHEDULED',
    OrderStatus.collecte => 'COLLECTED',
    OrderStatus.enTraitement => 'PROCESSING',
    OrderStatus.pret => 'READY',
    OrderStatus.enLivraison => 'DELIVERY_ASSIGNED',
    OrderStatus.livre => 'DELIVERED',
  };

  Map<String, dynamic> _asJson(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw const AppException('Réponse de commande invalide.');
  }

  String _string(Object? value, String field) {
    if (value is String && value.isNotEmpty) return value;
    throw AppException('Champ "$field" manquant dans la commande.');
  }

  int _number(Object? value, String field) {
    if (value is num) return value.toInt();
    throw AppException('Champ "$field" invalide dans la commande.');
  }
}
