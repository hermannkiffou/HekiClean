// Entités de la boutique Heki Clean (produits cosmétiques et d'hygiène).

class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.description,
    this.category = 'Divers',
    this.imageUrl,
    this.active = true,
  });

  final String id;
  final String name;
  final int price;
  final int stock;
  final String? description;
  final String category;
  final String? imageUrl;
  final bool active;

  bool get available => active && stock > 0;
}

enum ShopOrderStatus {
  pendingApproval('PENDING_APPROVAL'),
  approved('APPROVED'),
  preparing('PREPARING'),
  ready('READY'),
  outForDelivery('OUT_FOR_DELIVERY'),
  delivered('DELIVERED'),
  cancelled('CANCELLED');

  const ShopOrderStatus(this.backendName);

  final String backendName;

  static ShopOrderStatus fromBackend(String? value) {
    for (final status in ShopOrderStatus.values) {
      if (status.backendName == value) return status;
    }
    return ShopOrderStatus.pendingApproval;
  }

  String get labelFr => switch (this) {
    ShopOrderStatus.pendingApproval => 'En attente d’approbation',
    ShopOrderStatus.approved => 'Approuvée',
    ShopOrderStatus.preparing => 'En préparation',
    ShopOrderStatus.ready => 'Prête',
    ShopOrderStatus.outForDelivery => 'En livraison',
    ShopOrderStatus.delivered => 'Livrée',
    ShopOrderStatus.cancelled => 'Annulée',
  };

  String get labelEn => switch (this) {
    ShopOrderStatus.pendingApproval => 'Awaiting approval',
    ShopOrderStatus.approved => 'Approved',
    ShopOrderStatus.preparing => 'Preparing',
    ShopOrderStatus.ready => 'Ready',
    ShopOrderStatus.outForDelivery => 'Out for delivery',
    ShopOrderStatus.delivered => 'Delivered',
    ShopOrderStatus.cancelled => 'Cancelled',
  };

  /// Prochain statut proposé à l'administrateur.
  ShopOrderStatus? get next => switch (this) {
    ShopOrderStatus.pendingApproval => ShopOrderStatus.approved,
    ShopOrderStatus.approved => ShopOrderStatus.preparing,
    ShopOrderStatus.preparing => ShopOrderStatus.ready,
    ShopOrderStatus.ready => ShopOrderStatus.outForDelivery,
    ShopOrderStatus.outForDelivery => ShopOrderStatus.delivered,
    ShopOrderStatus.delivered => null,
    ShopOrderStatus.cancelled => null,
  };
}

class ShopOrderLine {
  const ShopOrderLine({
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.total,
  });

  final String? productId;
  final String name;
  final int unitPrice;
  final int quantity;
  final int total;
}

class ShopOrder {
  const ShopOrder({
    required this.id,
    required this.status,
    required this.addressLabel,
    required this.addressDetails,
    required this.subtotal,
    required this.logisticsFee,
    required this.total,
    required this.paidAmount,
    required this.paymentMethod,
    required this.createdAt,
    this.customerId,
    this.customerName,
    this.balanceDue,
    this.lines = const [],
  });

  final String id;
  final ShopOrderStatus status;
  final String addressLabel;
  final String addressDetails;
  final int subtotal;
  final int logisticsFee;
  final int total;
  final int paidAmount;
  final int? balanceDue;
  final String paymentMethod;
  final DateTime createdAt;
  final String? customerId;
  final String? customerName;
  final List<ShopOrderLine> lines;

  int get remainingBalance =>
      balanceDue ?? (total - paidAmount).clamp(0, total);

  bool get isDelivered => status == ShopOrderStatus.delivered;

  bool get isFullyPaid => remainingBalance <= 0;

  bool get canPay =>
      status != ShopOrderStatus.delivered &&
      status != ShopOrderStatus.cancelled &&
      !isFullyPaid;
}

class ShopEvent {
  const ShopEvent({
    required this.id,
    required this.orderId,
    required this.status,
    required this.kind,
    required this.occurredAt,
    this.note,
  });

  final String id;
  final String orderId;
  final String status;
  final String kind;
  final DateTime occurredAt;
  final String? note;

  bool get isPayment => kind == 'PAYMENT';
}

class ShopCartLine {
  const ShopCartLine({required this.product, required this.quantity});

  final ShopProduct product;
  final int quantity;

  int get total => product.price * quantity;
}

/// Panier boutique immuable, calqué sur celui de la blanchisserie.
class ShopCart {
  const ShopCart._(this._lines);

  const ShopCart.empty() : _lines = const {};

  final Map<String, ShopCartLine> _lines;

  List<ShopCartLine> get lines => _lines.values.toList(growable: false);
  bool get isEmpty => _lines.isEmpty;
  int get itemCount =>
      _lines.values.fold(0, (sum, line) => sum + line.quantity);
  int get subtotal => _lines.values.fold(0, (sum, line) => sum + line.total);

  int quantityOf(ShopProduct product) => _lines[product.id]?.quantity ?? 0;

  ShopCart add(ShopProduct product) {
    if (!product.available || quantityOf(product) >= product.stock) return this;
    final next = Map<String, ShopCartLine>.from(_lines);
    next[product.id] = ShopCartLine(
      product: product,
      quantity: quantityOf(product) + 1,
    );
    return ShopCart._(next);
  }

  ShopCart remove(ShopProduct product) {
    final next = Map<String, ShopCartLine>.from(_lines);
    final current = quantityOf(product);
    if (current <= 1) {
      next.remove(product.id);
    } else {
      next[product.id] = ShopCartLine(product: product, quantity: current - 1);
    }
    return ShopCart._(next);
  }

  ShopCart clear() => const ShopCart.empty();
}
