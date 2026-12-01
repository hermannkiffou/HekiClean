import '../entities/cart.dart';
import '../entities/order_pricing.dart';

class CalculateOrderPricing {
  const CalculateOrderPricing();

  /// Frais fixes de ramassage + livraison à domicile (FCFA).
  static const logisticsFee = 1000;

  OrderPricing call(Cart cart) {
    return OrderPricing(
      subtotal: cart.subtotal,
      logisticsFee: cart.isEmpty ? 0 : logisticsFee,
    );
  }
}
