import '../entities/clothing_item.dart';
import '../repositories/catalog_repository.dart';

class GetItems {
  const GetItems(this._repository);

  final CatalogRepository _repository;

  Future<List<ClothingItem>> call() => _repository.getItems();
}
