import '../entities/time_slot.dart';
import '../repositories/checkout_repository.dart';

class GetTimeSlots {
  const GetTimeSlots(this._repository);

  final CheckoutRepository _repository;

  Future<List<TimeSlot>> call() => _repository.getTimeSlots();
}
