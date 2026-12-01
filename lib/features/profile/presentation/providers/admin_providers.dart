import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/admin_data_source.dart';
import '../../data/repositories/admin_repository_impl.dart';
import '../../domain/entities/admin_customer.dart';
import '../../domain/entities/admin_payment.dart';
import '../../domain/entities/admin_laundry.dart';
import '../../domain/entities/admin_catalog_item.dart';
import '../../domain/entities/admin_order_history.dart';
import '../../domain/entities/admin_order_payment.dart';
import '../../domain/repositories/admin_repository.dart';
import '../../domain/usecases/get_admin_customers.dart';
import '../../domain/usecases/get_admin_payments.dart';
import '../../domain/usecases/get_admin_order_events.dart';
import '../../domain/usecases/get_order_history.dart';
import '../../domain/usecases/get_order_payments.dart';
import '../../domain/usecases/record_admin_payment.dart';
import '../../domain/usecases/get_admin_laundries.dart';
import '../../domain/usecases/save_admin_laundry.dart';
import '../../domain/usecases/get_admin_catalog.dart';
import '../../domain/usecases/save_admin_catalog_item.dart';
import '../../domain/usecases/assign_order_to_laundry.dart';

final adminDataSourceProvider = Provider<AdminDataSource>(
  (ref) => AdminRemoteDataSource(ref.watch(apiClientProvider)),
);

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepositoryImpl(ref.watch(adminDataSourceProvider)),
);

final getAdminCustomersProvider = Provider(
  (ref) => GetAdminCustomers(ref.watch(adminRepositoryProvider)),
);
final getAdminPaymentsProvider = Provider(
  (ref) => GetAdminPayments(ref.watch(adminRepositoryProvider)),
);
final recordAdminPaymentProvider = Provider(
  (ref) => RecordAdminPayment(ref.watch(adminRepositoryProvider)),
);
final getAdminLaundriesProvider = Provider(
  (ref) => GetAdminLaundries(ref.watch(adminRepositoryProvider)),
);
final saveAdminLaundryProvider = Provider(
  (ref) => SaveAdminLaundry(ref.watch(adminRepositoryProvider)),
);
final getAdminCatalogCategoriesProvider = Provider(
  (ref) => GetAdminCatalogCategories(ref.watch(adminRepositoryProvider)),
);
final getAdminCatalogItemsProvider = Provider(
  (ref) => GetAdminCatalogItems(ref.watch(adminRepositoryProvider)),
);
final saveAdminCatalogItemProvider = Provider(
  (ref) => SaveAdminCatalogItem(ref.watch(adminRepositoryProvider)),
);
final assignOrderToLaundryProvider = Provider(
  (ref) => AssignOrderToLaundry(ref.watch(adminRepositoryProvider)),
);
final getOrderPaymentsProvider = Provider(
  (ref) => GetOrderPayments(ref.watch(adminRepositoryProvider)),
);
final getOrderHistoryProvider = Provider(
  (ref) => GetOrderHistory(ref.watch(adminRepositoryProvider)),
);
final getAdminOrderEventsProvider = Provider(
  (ref) => GetAdminOrderEvents(ref.watch(adminRepositoryProvider)),
);

final adminCustomersProvider = FutureProvider<List<AdminCustomer>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  return ref.watch(getAdminCustomersProvider)();
});

final adminPaymentsProvider = FutureProvider<List<AdminPayment>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  return ref.watch(getAdminPaymentsProvider)();
});

/// Paiements individuels d'une commande (rechargés à chaque ouverture).
final orderPaymentsProvider = FutureProvider.autoDispose
    .family<List<AdminOrderPayment>, String>((ref, orderId) {
      return ref.watch(getOrderPaymentsProvider)(orderId);
    });

/// Historique des étapes et paiements d'une commande.
final orderHistoryProvider = FutureProvider.autoDispose
    .family<List<AdminOrderHistoryEntry>, String>((ref, orderId) {
      return ref.watch(getOrderHistoryProvider)(orderId);
    });

final adminLaundriesProvider = FutureProvider<List<AdminLaundry>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  return ref.watch(getAdminLaundriesProvider)();
});

final adminCatalogCategoriesProvider =
    FutureProvider<List<AdminCatalogCategory>>(
      (ref) => ref.watch(getAdminCatalogCategoriesProvider)(),
    );

final adminCatalogItemsProvider = FutureProvider<List<AdminCatalogItem>>((ref) {
  final timer = Timer.periodic(
    const Duration(seconds: 30),
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(timer.cancel);
  return ref.watch(getAdminCatalogItemsProvider)();
});
