import '../entities/admin_payment.dart';
import '../repositories/admin_repository.dart';

class GetAdminPayments {
  const GetAdminPayments(this._repository);
  final AdminRepository _repository;
  Future<List<AdminPayment>> call() => _repository.getPayments();
}
