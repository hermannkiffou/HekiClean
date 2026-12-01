import '../../domain/entities/clothing_item.dart';
import '../../domain/entities/service_category.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/error/app_exception.dart';

abstract class CatalogDataSource {
  Future<List<ServiceCategory>> fetchCategories();

  Future<List<ClothingItem>> fetchItems();
}

class CatalogRemoteDataSource implements CatalogDataSource {
  const CatalogRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ServiceCategory>> fetchCategories() async {
    final response = await _apiClient.getJson('/catalog/categories');
    if (response is! List) {
      throw const AppException('Réponse inattendue du catalogue.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          return ServiceCategory(
            type: _serviceType(json['type']),
            name: _asString(json['name'], 'name'),
            description: json['description'] as String? ?? '',
            iconKey: json['iconKey'] as String? ?? '',
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<ClothingItem>> fetchItems() async {
    final response = await _apiClient.getJson('/catalog/services');
    if (response is! List) {
      throw const AppException('Réponse inattendue du catalogue.');
    }
    return response
        .map((entry) {
          final json = _asJson(entry);
          final price = json['price'];
          if (price is! num) {
            throw const AppException(
              'Prix de service invalide dans le catalogue.',
            );
          }
          return ClothingItem(
            id: _asString(json['id'], 'id'),
            name: _asString(json['name'], 'name'),
            service: _serviceType(json['service']),
            price: price.toInt(),
            iconKey: json['iconKey'] as String? ?? '',
          );
        })
        .toList(growable: false);
  }

  Map<String, dynamic> _asJson(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw const AppException('Article invalide dans le catalogue.');
  }

  String _asString(Object? value, String field) {
    if (value is String && value.isNotEmpty) return value;
    throw AppException('Champ "$field" manquant dans le catalogue.');
  }

  ServiceType _serviceType(Object? value) => switch (value) {
    'lavage' => ServiceType.lavage,
    'repassage' => ServiceType.repassage,
    'pressing' => ServiceType.pressing,
    'nettoyageSec' => ServiceType.nettoyageSec,
    'lingeDeMaison' => ServiceType.lingeDeMaison,
    _ => throw const AppException('Type de service inconnu dans le catalogue.'),
  };
}

/// Catalogue factice (prix en FCFA). À remplacer par un appel API réel.
class CatalogMockDataSource implements CatalogDataSource {
  static const categories = [
    ServiceCategory(
      type: ServiceType.lavage,
      name: 'Lavage',
      description: 'Lavage en machine, séchage inclus.',
      iconKey: 'washer',
    ),
    ServiceCategory(
      type: ServiceType.repassage,
      name: 'Repassage',
      description: 'Repassage soigné, plis nets.',
      iconKey: 'iron',
    ),
    ServiceCategory(
      type: ServiceType.pressing,
      name: 'Pressing',
      description: 'Lavage et repassage complets.',
      iconKey: 'hanger',
    ),
    ServiceCategory(
      type: ServiceType.nettoyageSec,
      name: 'Nettoyage à sec',
      description: 'Pour les tissus délicats et les costumes.',
      iconKey: 'dry',
    ),
    ServiceCategory(
      type: ServiceType.lingeDeMaison,
      name: 'Linge de maison',
      description: 'Couettes, draps et rideaux.',
      iconKey: 'bed',
    ),
  ];

  static const items = [
    ClothingItem(
      id: 'chemise',
      name: 'Chemise',
      service: ServiceType.pressing,
      price: 1000,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'pantalon',
      name: 'Pantalon',
      service: ServiceType.pressing,
      price: 1200,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'robe',
      name: 'Robe',
      service: ServiceType.pressing,
      price: 2000,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'costume',
      name: 'Costume 2 pièces',
      service: ServiceType.nettoyageSec,
      price: 4500,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'boubou',
      name: 'Boubou brodé',
      service: ServiceType.nettoyageSec,
      price: 3500,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'veste',
      name: 'Veste / Blazer',
      service: ServiceType.nettoyageSec,
      price: 2800,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'tshirt',
      name: 'T-shirt',
      service: ServiceType.lavage,
      price: 700,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'jean',
      name: 'Jean',
      service: ServiceType.lavage,
      price: 1100,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'pull',
      name: 'Pull / Gilet',
      service: ServiceType.lavage,
      price: 1300,
      iconKey: 'shirt',
    ),
    ClothingItem(
      id: 'chemise-repassage',
      name: 'Chemise (repassage seul)',
      service: ServiceType.repassage,
      price: 500,
      iconKey: 'iron',
    ),
    ClothingItem(
      id: 'pantalon-repassage',
      name: 'Pantalon (repassage seul)',
      service: ServiceType.repassage,
      price: 600,
      iconKey: 'iron',
    ),
    ClothingItem(
      id: 'drap',
      name: 'Drap de lit',
      service: ServiceType.lingeDeMaison,
      price: 1800,
      iconKey: 'bed',
    ),
    ClothingItem(
      id: 'couette',
      name: 'Couette (2 places)',
      service: ServiceType.lingeDeMaison,
      price: 6000,
      iconKey: 'bed',
    ),
    ClothingItem(
      id: 'rideau',
      name: 'Rideau',
      service: ServiceType.lingeDeMaison,
      price: 3000,
      iconKey: 'curtain',
    ),
  ];

  @override
  Future<List<ServiceCategory>> fetchCategories() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return categories;
  }

  @override
  Future<List<ClothingItem>> fetchItems() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return items;
  }
}
