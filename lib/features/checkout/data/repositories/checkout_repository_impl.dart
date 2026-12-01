import '../../domain/entities/address.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/checkout_data_source.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  const CheckoutRepositoryImpl(this._dataSource);

  final CheckoutDataSource _dataSource;

  @override
  Future<List<Address>> getAddresses() => _dataSource.fetchAddresses();

  @override
  Future<Address> addAddress({
    required String label,
    required String details,
  }) => _dataSource.createAddress(label: label, details: details);

  @override
  Future<List<TimeSlot>> getTimeSlots() => _dataSource.fetchTimeSlots();

  @override
  Future<List<PaymentMethod>> getPaymentMethods() =>
      _dataSource.fetchPaymentMethods();
}
