import '../../domain/entities/clothing_item.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_data_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._dataSource);

  final CatalogDataSource _dataSource;

  @override
  Future<List<ServiceCategory>> getCategories() =>
      _dataSource.fetchCategories();

  @override
  Future<List<ClothingItem>> getItems() => _dataSource.fetchItems();
}
