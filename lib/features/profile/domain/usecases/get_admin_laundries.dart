import '../entities/admin_laundry.dart';
import '../repositories/admin_repository.dart';

class GetAdminLaundries {
  const GetAdminLaundries(this._repository);
  final AdminRepository _repository;
  Future<List<AdminLaundry>> call() => _repository.getLaundries();
}
