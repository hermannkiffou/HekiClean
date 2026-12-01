import 'service_category.dart';

class ClothingItem {
  const ClothingItem({
    required this.id,
    required this.name,
    required this.service,
    required this.price,
    required this.iconKey,
  });

  final String id;
  final String name;
  final ServiceType service;

  /// Prix unitaire en FCFA.
  final int price;
  final String iconKey;
}
