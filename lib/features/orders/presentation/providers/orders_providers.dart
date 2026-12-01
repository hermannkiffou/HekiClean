import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/orders_data_source.dart';
import '../../data/repositories/orders_repository_impl.dart';
import '../../domain/entities/laundry_order.dart';
import '../../domain/usecases/get_order_status_updates.dart';
import '../../domain/repositories/orders_repository.dart';
import '../../domain/usecases/get_order_by_id.dart';
import '../../domain/usecases/get_admin_orders.dart';
import '../../domain/usecases/get_orders.dart';
import '../../domain/usecases/place_order.dart';
import '../../domain/usecases/record_order_payment.dart';
import '../../domain/usecases/update_order_status.dart';

// --- Injection de dépendances -------------------------------------------

final ordersDataSourceProvider = Provider<OrdersDataSource>(
  (ref) => OrdersRemoteDataSource(ref.watch(apiClientProvider)),
);

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepositoryImpl(ref.watch(ordersDataSourceProvider)),
);

final getOrdersProvider = Provider(
  (ref) => GetOrders(ref.watch(ordersRepositoryProvider)),
);
final getOrderByIdProvider = Provider(
  (ref) => GetOrderById(ref.watch(ordersRepositoryProvider)),
);
final placeOrderProvider = Provider(
  (ref) => PlaceOrder(ref.watch(ordersRepositoryProvider)),
);
final getAdminOrdersProvider = Provider(
  (ref) => GetAdminOrders(ref.watch(ordersRepositoryProvider)),
);
final updateOrderStatusProvider = Provider(
  (ref) => UpdateOrderStatus(ref.watch(ordersRepositoryProvider)),
);
final recordOrderPaymentProvider = Provider(
  (ref) => RecordOrderPayment(ref.watch(ordersRepositoryProvider)),
);
final getOrderStatusUpdatesProvider = Provider(
  (ref) => GetOrderStatusUpdates(ref.watch(ordersRepositoryProvider)),
);

// --- État ---------------------------------------------------------------

final ordersProvider = FutureProvider<List<LaundryOrder>>((ref) {
  final refreshTimer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(refreshTimer.cancel);
  return ref.watch(getOrdersProvider)();
});

final adminOrdersProvider = FutureProvider<List<LaundryOrder>>((ref) {
  final refreshTimer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(refreshTimer.cancel);
  return ref.watch(getAdminOrdersProvider)();
});

final orderByIdProvider = FutureProvider.family<LaundryOrder?, String>((
  ref,
  id,
) {
  return ref.watch(ordersProvider.future).then((orders) {
    for (final order in orders) {
      if (order.id == id) return order;
    }
    return null;
  });
});

/// Première commande non livrée (la plus récente), ou null.
final currentOrderProvider = FutureProvider<LaundryOrder?>((ref) async {
  final orders = await ref.watch(ordersProvider.future);
  for (final order in orders) {
    if (!order.isDelivered) return order;
  }
  return null;
});
