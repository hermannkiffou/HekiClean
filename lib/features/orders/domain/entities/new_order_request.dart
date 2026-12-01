import '../../../cart/domain/entities/cart.dart';
import '../../../checkout/domain/entities/address.dart';
import '../../../checkout/domain/entities/payment_method.dart';

/// Données nécessaires pour passer une commande.
class NewOrderRequest {
  const NewOrderRequest({
    required this.lines,
    required this.address,
    required this.pickupDate,
    required this.pickupSlot,
    required this.deliveryDate,
    required this.deliverySlot,
    required this.payment,
    required this.logisticsFee,
  });

  final List<CartLine> lines;
  final Address address;
  final DateTime pickupDate;
  final String pickupSlot;
  final DateTime deliveryDate;
  final String deliverySlot;
  final PaymentMethod payment;
  final int logisticsFee;
}
