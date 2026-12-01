import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/shop_data_source.dart';
import '../../domain/entities/shop_entities.dart';

// --- Injection de dépendances -------------------------------------------

final shopDataSourceProvider = Provider<ShopDataSource>(
  (ref) => ShopRemoteDataSource(ref.watch(apiClientProvider)),
);

/// Frais de livraison fixes de la boutique (FCFA).
final shopDeliveryFeeProvider = Provider<int>((ref) => 1000);

// --- Catalogue -----------------------------------------------------------

final shopProductsProvider = FutureProvider<List<ShopProduct>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  return ref.watch(shopDataSourceProvider).fetchProducts();
});

// --- Panier --------------------------------------------------------------

class ShopCartNotifier extends Notifier<ShopCart> {
  @override
  ShopCart build() {
    // Un changement de compte reconstruit le notifier : le panier est vidé.
    ref.watch(authControllerProvider);
    return const ShopCart.empty();
  }

  void add(ShopProduct product) => state = state.add(product);

  void remove(ShopProduct product) => state = state.remove(product);

  void clear() => state = const ShopCart.empty();
}

final shopCartProvider = NotifierProvider<ShopCartNotifier, ShopCart>(
  ShopCartNotifier.new,
);

// --- Commandes client ----------------------------------------------------

final shopOrdersProvider = FutureProvider<List<ShopOrder>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  if (ref.watch(authControllerProvider) == null) {
    return Future.value(const <ShopOrder>[]);
  }
  return ref.watch(shopDataSourceProvider).fetchOrders();
});

final shopOrderByIdProvider = FutureProvider.family<ShopOrder?, String>((
  ref,
  id,
) async {
  final orders = await ref.watch(shopOrdersProvider.future);
  for (final order in orders) {
    if (order.id == id) return order;
  }
  return null;
});

/// Étapes et paiements des commandes boutique du client connecté.
final shopClientEventsProvider = FutureProvider<List<ShopEvent>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 20),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  if (ref.watch(authControllerProvider) == null) {
    return Future.value(const <ShopEvent>[]);
  }
  final since = DateTime.now().toUtc().subtract(const Duration(days: 365));
  return ref.watch(shopDataSourceProvider).fetchEvents(since);
});

// --- Volet administration ------------------------------------------------

final shopAdminOrdersProvider = FutureProvider<List<ShopOrder>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  return ref.watch(shopDataSourceProvider).fetchOrders(admin: true);
});

final shopAdminProductsProvider = FutureProvider<List<ShopProduct>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  return ref.watch(shopDataSourceProvider).fetchProducts(admin: true);
});

final shopAdminEventsProvider = FutureProvider<List<ShopEvent>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  final since = DateTime.now().toUtc().subtract(const Duration(days: 365));
  return ref.watch(shopDataSourceProvider).fetchEvents(since, admin: true);
});

final shopAdminHistoryProvider = FutureProvider.family<List<ShopEvent>, String>(
  (ref, orderId) {
    return ref.watch(shopDataSourceProvider).fetchHistory(orderId);
  },
);
