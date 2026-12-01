import 'package:flutter/material.dart';

import '../../domain/entities/shop_entities.dart';

/// Représentation visuelle des étapes de la boutique, partagée entre le suivi
/// client, le volet administrateur et les notifications.
IconData shopStatusIcon(ShopOrderStatus status) => switch (status) {
  ShopOrderStatus.pendingApproval => Icons.pending_actions_outlined,
  ShopOrderStatus.approved => Icons.check_circle_outline,
  ShopOrderStatus.preparing => Icons.inventory_2_outlined,
  ShopOrderStatus.ready => Icons.shopping_bag_outlined,
  ShopOrderStatus.outForDelivery => Icons.delivery_dining_outlined,
  ShopOrderStatus.delivered => Icons.check_circle_rounded,
  ShopOrderStatus.cancelled => Icons.cancel_outlined,
};

String shopStatusLabel(ShopOrderStatus status, {required bool english}) =>
    english ? status.labelEn : status.labelFr;

String shopStatusDescription(ShopOrderStatus status, {required bool english}) {
  if (english) {
    return switch (status) {
      ShopOrderStatus.pendingApproval =>
        'Your order is waiting for the Heki Clean team to approve it.',
      ShopOrderStatus.approved =>
        'Your order has been approved. Preparation will begin shortly.',
      ShopOrderStatus.preparing => 'Your products are being prepared.',
      ShopOrderStatus.ready => 'Your order is ready for delivery.',
      ShopOrderStatus.outForDelivery => 'Your order is on its way.',
      ShopOrderStatus.delivered => 'Your order has been delivered. Thank you!',
      ShopOrderStatus.cancelled => 'This order has been cancelled.',
    };
  }
  return switch (status) {
    ShopOrderStatus.pendingApproval =>
      'Votre commande attend l’approbation de l’équipe Heki Clean.',
    ShopOrderStatus.approved =>
      'Votre commande est approuvée. La préparation va bientôt commencer.',
    ShopOrderStatus.preparing => 'Vos produits sont en cours de préparation.',
    ShopOrderStatus.ready => 'Votre commande est prête pour la livraison.',
    ShopOrderStatus.outForDelivery => 'Votre commande est en route.',
    ShopOrderStatus.delivered => 'Votre commande a été livrée. Merci !',
    ShopOrderStatus.cancelled => 'Cette commande a été annulée.',
  };
}

/// Position de l'étape courante dans la barre de progression (1-based).
({int step, int total}) shopProgress(ShopOrderStatus status) {
  final steps = ShopOrderStatus.values
      .where((item) => item != ShopOrderStatus.cancelled)
      .toList(growable: false);
  final index = steps.indexOf(status);
  return (step: index < 0 ? 1 : index + 1, total: steps.length);
}
