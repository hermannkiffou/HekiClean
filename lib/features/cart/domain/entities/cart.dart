import '../../../catalog/domain/entities/clothing_item.dart';

class CartLine {
  const CartLine({required this.item, required this.quantity});

  final ClothingItem item;
  final int quantity;

  int get total => item.price * quantity;
}

/// Panier immuable : chaque opération renvoie un nouveau panier.
class Cart {
  const Cart._(this._lines);

  const Cart.empty() : _lines = const {};

  final Map<String, CartLine> _lines;

  List<CartLine> get lines => _lines.values.toList(growable: false);

  bool get isEmpty => _lines.isEmpty;

  int get itemCount =>
      _lines.values.fold(0, (sum, line) => sum + line.quantity);

  int get subtotal => _lines.values.fold(0, (sum, line) => sum + line.total);

  int quantityOf(ClothingItem item) => _lines[item.id]?.quantity ?? 0;

  Cart add(ClothingItem item) {
    final next = Map<String, CartLine>.from(_lines);
    next[item.id] = CartLine(item: item, quantity: quantityOf(item) + 1);
    return Cart._(next);
  }

  Cart remove(ClothingItem item) {
    final next = Map<String, CartLine>.from(_lines);
    final current = quantityOf(item);
    if (current <= 1) {
      next.remove(item.id);
    } else {
      next[item.id] = CartLine(item: item, quantity: current - 1);
    }
    return Cart._(next);
  }
}
