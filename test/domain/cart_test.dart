import 'package:flutter_test/flutter_test.dart';
import 'package:heki_clean/core/utils/formatters.dart';
import 'package:heki_clean/features/cart/domain/entities/cart.dart';
import 'package:heki_clean/features/cart/domain/usecases/calculate_order_pricing.dart';
import 'package:heki_clean/features/catalog/domain/entities/clothing_item.dart';
import 'package:heki_clean/features/catalog/domain/entities/service_category.dart';

const _shirt = ClothingItem(
  id: 'chemise',
  name: 'Chemise',
  service: ServiceType.pressing,
  price: 1000,
  iconKey: 'shirt',
);

const _suit = ClothingItem(
  id: 'costume',
  name: 'Costume 2 pièces',
  service: ServiceType.nettoyageSec,
  price: 4500,
  iconKey: 'shirt',
);

void main() {
  group('Cart', () {
    test('un panier vide n\'a ni article ni montant', () {
      const cart = Cart.empty();
      expect(cart.isEmpty, isTrue);
      expect(cart.itemCount, 0);
      expect(cart.subtotal, 0);
    });

    test('ajouter incrémente la quantité et le sous-total', () {
      final cart = const Cart.empty().add(_shirt).add(_shirt).add(_suit);
      expect(cart.quantityOf(_shirt), 2);
      expect(cart.itemCount, 3);
      expect(cart.subtotal, 6500);
    });

    test('retirer décrémente puis supprime la ligne à zéro', () {
      var cart = const Cart.empty().add(_shirt).add(_shirt);
      cart = cart.remove(_shirt);
      expect(cart.quantityOf(_shirt), 1);
      cart = cart.remove(_shirt);
      expect(cart.isEmpty, isTrue);
    });

    test('le panier est immuable', () {
      const original = Cart.empty();
      original.add(_shirt);
      expect(original.isEmpty, isTrue);
    });
  });

  group('CalculateOrderPricing', () {
    const calculate = CalculateOrderPricing();

    test('pas de frais de livraison pour un panier vide', () {
      final pricing = calculate(const Cart.empty());
      expect(pricing.logisticsFee, 0);
      expect(pricing.total, 0);
    });

    test('ajoute les frais fixes de ramassage et livraison', () {
      final pricing = calculate(const Cart.empty().add(_suit));
      expect(pricing.subtotal, 4500);
      expect(pricing.logisticsFee, CalculateOrderPricing.logisticsFee);
      expect(pricing.total, 5500);
    });
  });

  group('formatters', () {
    test('formatFcfa sépare les milliers', () {
      expect(formatFcfa(12500), '12\u00A0500\u00A0FCFA');
      expect(formatFcfa(700), '700\u00A0FCFA');
      expect(formatFcfa(0), '0\u00A0FCFA');
    });

    test('formatLongDate est en français', () {
      expect(formatLongDate(DateTime(2026, 11, 9)), 'lundi 9 novembre');
    });
  });
}
