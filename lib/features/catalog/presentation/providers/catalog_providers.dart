import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_providers.dart';
import '../../data/datasources/catalog_data_source.dart';
import '../../data/repositories/catalog_repository_impl.dart';
import '../../domain/entities/clothing_item.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/get_items.dart';

// --- Injection de dépendances -------------------------------------------

final catalogDataSourceProvider = Provider<CatalogDataSource>(
  (ref) => CatalogRemoteDataSource(
    ApiClient(
      client: ref.watch(httpClientProvider),
      readAccessToken: () async => null,
      baseUrl: apiBaseUrl,
    ),
  ),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepositoryImpl(ref.watch(catalogDataSourceProvider)),
);

final getCategoriesProvider = Provider(
  (ref) => GetCategories(ref.watch(catalogRepositoryProvider)),
);
final getItemsProvider = Provider(
  (ref) => GetItems(ref.watch(catalogRepositoryProvider)),
);

// --- État ---------------------------------------------------------------

final categoriesProvider = FutureProvider<List<ServiceCategory>>(
  (ref) => ref.watch(getCategoriesProvider)(),
);

final itemsProvider = FutureProvider<List<ClothingItem>>(
  (ref) => ref.watch(getItemsProvider)(),
);

/// Filtre de service actif dans le catalogue (null = tous).
class ServiceFilterNotifier extends Notifier<ServiceType?> {
  @override
  ServiceType? build() => null;

  void select(ServiceType? type) => state = type;
}

final serviceFilterProvider =
    NotifierProvider<ServiceFilterNotifier, ServiceType?>(
      ServiceFilterNotifier.new,
    );

final filteredItemsProvider = Provider<AsyncValue<List<ClothingItem>>>((ref) {
  final items = ref.watch(itemsProvider);
  final filter = ref.watch(serviceFilterProvider);
  return items.whenData(
    (list) => filter == null
        ? list
        : list.where((item) => item.service == filter).toList(),
  );
});
