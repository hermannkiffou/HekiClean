import '../entities/admin_customer.dart';
import '../repositories/admin_repository.dart';

class GetAdminCustomers {
  const GetAdminCustomers(this._repository);
  final AdminRepository _repository;
  Future<List<AdminCustomer>> call() => _repository.getCustomers();
}
