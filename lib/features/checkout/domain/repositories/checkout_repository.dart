import '../entities/address.dart';
import '../entities/payment_method.dart';
import '../entities/time_slot.dart';

abstract class CheckoutRepository {
  Future<List<Address>> getAddresses();

  Future<Address> addAddress({required String label, required String details});

  Future<List<TimeSlot>> getTimeSlots();

  Future<List<PaymentMethod>> getPaymentMethods();
}
