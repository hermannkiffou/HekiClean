import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/checkout_data_source.dart';
import '../../data/repositories/checkout_repository_impl.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../../domain/usecases/add_address.dart';
import '../../domain/usecases/get_addresses.dart';
import '../../domain/usecases/get_payment_methods.dart';
import '../../domain/usecases/get_time_slots.dart';

// --- Injection de dépendances -------------------------------------------

final checkoutDataSourceProvider = Provider<CheckoutDataSource>(
  (ref) => CheckoutRemoteDataSource(ref.watch(apiClientProvider)),
);

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepositoryImpl(ref.watch(checkoutDataSourceProvider)),
);

final getAddressesProvider = Provider(
  (ref) => GetAddresses(ref.watch(checkoutRepositoryProvider)),
);
final addAddressProvider = Provider(
  (ref) => AddAddress(ref.watch(checkoutRepositoryProvider)),
);
final getTimeSlotsProvider = Provider(
  (ref) => GetTimeSlots(ref.watch(checkoutRepositoryProvider)),
);
final getPaymentMethodsProvider = Provider(
  (ref) => GetPaymentMethods(ref.watch(checkoutRepositoryProvider)),
);

// --- État ---------------------------------------------------------------

final addressesProvider = FutureProvider<List<Address>>((ref) async {
  final user = ref.watch(authControllerProvider);
  if (user == null) return const [];
  return ref.watch(getAddressesProvider)();
});

final timeSlotsProvider = FutureProvider<List<TimeSlot>>(
  (ref) => ref.watch(getTimeSlotsProvider)(),
);

final paymentMethodsProvider = FutureProvider<List<PaymentMethod>>(
  (ref) => ref.watch(getPaymentMethodsProvider)(),
);

/// Choix de planification faits avant le paiement.
class CheckoutDraft {
  const CheckoutDraft({
    this.address,
    required this.pickupDate,
    required this.pickupSlot,
    required this.deliveryDate,
    required this.deliverySlot,
  });

  final Address? address;
  final DateTime pickupDate;
  final String pickupSlot;
  final DateTime deliveryDate;
  final String deliverySlot;
}

class CheckoutNotifier extends Notifier<CheckoutDraft> {
  @override
  CheckoutDraft build() {
    ref.watch(authControllerProvider);
    final today = DateTime.now();
    return CheckoutDraft(
      pickupDate: today.add(const Duration(days: 1)),
      pickupSlot: '08h - 10h',
      deliveryDate: today.add(const Duration(days: 2)),
      deliverySlot: '16h - 18h',
    );
  }

  void setSchedule({
    required Address address,
    required DateTime pickupDate,
    required String pickupSlot,
    required DateTime deliveryDate,
    required String deliverySlot,
  }) {
    state = CheckoutDraft(
      address: address,
      pickupDate: pickupDate,
      pickupSlot: pickupSlot,
      deliveryDate: deliveryDate,
      deliverySlot: deliverySlot,
    );
  }
}

final checkoutProvider = NotifierProvider<CheckoutNotifier, CheckoutDraft>(
  CheckoutNotifier.new,
);
