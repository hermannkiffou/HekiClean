import '../repositories/admin_repository.dart';

class RecordAdminPayment {
  const RecordAdminPayment(this._repository);
  final AdminRepository _repository;

  Future<void> call({
    required String orderId,
    required int amount,
    required String method,
  }) => _repository.recordPayment(
    orderId: orderId,
    amount: amount,
    method: method,
  );
}
