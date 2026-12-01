import '../entities/service_category.dart';
import '../repositories/catalog_repository.dart';

class GetCategories {
  const GetCategories(this._repository);

  final CatalogRepository _repository;

  Future<List<ServiceCategory>> call() => _repository.getCategories();
}
