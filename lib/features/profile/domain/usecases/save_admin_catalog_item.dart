import '../entities/admin_catalog_item.dart';
import '../repositories/admin_repository.dart';

class SaveAdminCatalogItem {
  const SaveAdminCatalogItem(this._repository);
  final AdminRepository _repository;

  Future<AdminCatalogItem> call({
    String? id,
    required String categoryId,
    required String code,
    required String name,
    String? description,
    String? iconKey,
    required int price,
    required bool active,
  }) => _repository.saveCatalogItem(
    id: id,
    categoryId: categoryId,
    code: code,
    name: name,
    description: description,
    iconKey: iconKey,
    price: price,
    active: active,
  );
}
