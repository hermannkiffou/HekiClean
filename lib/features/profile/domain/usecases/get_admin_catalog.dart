import '../entities/admin_catalog_item.dart';
import '../repositories/admin_repository.dart';

class GetAdminCatalogCategories {
  const GetAdminCatalogCategories(this._repository);
  final AdminRepository _repository;
  Future<List<AdminCatalogCategory>> call() =>
      _repository.getCatalogCategories();
}

class GetAdminCatalogItems {
  const GetAdminCatalogItems(this._repository);
  final AdminRepository _repository;
  Future<List<AdminCatalogItem>> call() => _repository.getCatalogItems();
}
