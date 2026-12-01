import '../entities/clothing_item.dart';
import '../entities/service_category.dart';

abstract class CatalogRepository {
  Future<List<ServiceCategory>> getCategories();

  Future<List<ClothingItem>> getItems();
}
