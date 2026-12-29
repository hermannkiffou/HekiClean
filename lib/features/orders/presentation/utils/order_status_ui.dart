import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/app_text.dart';
import '../../domain/entities/order_status.dart';

/// Libellés et icônes des statuts (couche présentation uniquement).
extension OrderStatusUi on OrderStatus {
  String labelFor(BuildContext context) =>
      appText(context, label, switch (this) {
        OrderStatus.ramassagePrevu => 'Pickup scheduled',
        OrderStatus.collecte => 'Clothes collected',
        OrderStatus.enTraitement => 'In processing',
        OrderStatus.pret => 'Ready',
        OrderStatus.enLivraison => 'Out for delivery',
        OrderStatus.livre => 'Delivered',
      });

  String descriptionFor(BuildContext context) =>
      appText(context, description, switch (this) {
        OrderStatus.ramassagePrevu => 'Our courier will visit you soon.',
        OrderStatus.collecte => 'Your clothes have been picked up.',
        OrderStatus.enTraitement => 'Cleaning and ironing are underway.',
        OrderStatus.pret => 'Your laundry is ready for delivery.',
        OrderStatus.enLivraison => 'The courier is on the way to you.',
        OrderStatus.livre =>
          'Delivered to your door. Thank you for choosing Heki Clean.',
      });

  String get label => switch (this) {
    OrderStatus.ramassagePrevu => 'Ramassage prévu',
    OrderStatus.collecte => 'Vêtements collectés',
    OrderStatus.enTraitement => 'En traitement',
    OrderStatus.pret => 'Prêt',
    OrderStatus.enLivraison => 'En livraison',
    OrderStatus.livre => 'Livré',
  };

  String get description => switch (this) {
    OrderStatus.ramassagePrevu => 'Notre coursier passe chez vous bientôt.',
    OrderStatus.collecte => 'Vos vêtements ont été récupérés à domicile.',
    OrderStatus.enTraitement => 'Lavage et pressing en cours à l\'atelier.',
    OrderStatus.pret => 'Votre linge est prêt, la livraison se prépare.',
    OrderStatus.enLivraison => 'Le coursier est en route vers vous.',
    OrderStatus.livre =>
      'Livré à votre porte. Merci d\'avoir choisi Heki Clean.',
  };

  IconData get icon => switch (this) {
    OrderStatus.ramassagePrevu => Icons.event_available_outlined,
    OrderStatus.collecte => Icons.local_shipping_outlined,
    OrderStatus.enTraitement => Icons.local_laundry_service_outlined,
    OrderStatus.pret => Icons.inventory_2_outlined,
    OrderStatus.enLivraison => Icons.delivery_dining_outlined,
    OrderStatus.livre => Icons.check_circle_outline,
  };
}
