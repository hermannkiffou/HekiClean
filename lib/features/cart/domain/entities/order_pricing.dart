class OrderPricing {
  const OrderPricing({required this.subtotal, required this.logisticsFee});

  final int subtotal;

  /// Frais de ramassage et de livraison à domicile.
  final int logisticsFee;

  int get total => subtotal + logisticsFee;
}
