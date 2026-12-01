import '../repositories/admin_repository.dart';

class AssignOrderToLaundry {
  const AssignOrderToLaundry(this._repository);
  final AdminRepository _repository;

  Future<void> call({required String orderId, required String? laundryId}) =>
      _repository.assignOrderToLaundry(orderId: orderId, laundryId: laundryId);
}
