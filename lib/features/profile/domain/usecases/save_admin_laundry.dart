import '../entities/admin_laundry.dart';
import '../repositories/admin_repository.dart';

class SaveAdminLaundry {
  const SaveAdminLaundry(this._repository);
  final AdminRepository _repository;

  Future<AdminLaundry> call({
    String? id,
    required String name,
    String? contactName,
    required String phone,
    required String address,
    String? notes,
    required bool active,
  }) => _repository.saveLaundry(
    id: id,
    name: name,
    contactName: contactName,
    phone: phone,
    address: address,
    notes: notes,
    active: active,
  );
}
