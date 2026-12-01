import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/domain/entities/clothing_item.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/order_pricing.dart';
import '../../domain/usecases/calculate_order_pricing.dart';

class CartNotifier extends Notifier<Cart> {
  @override
  Cart build() => const Cart.empty();

  void add(ClothingItem item) => state = state.add(item);

  void remove(ClothingItem item) => state = state.remove(item);

  void clear() => state = const Cart.empty();
}

final cartProvider = NotifierProvider<CartNotifier, Cart>(CartNotifier.new);

final calculateOrderPricingProvider = Provider(
  (ref) => const CalculateOrderPricing(),
);

final pricingProvider = Provider<OrderPricing>(
  (ref) => ref.watch(calculateOrderPricingProvider)(ref.watch(cartProvider)),
);
