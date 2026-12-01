import '../../../../core/error/app_exception.dart';
import '../entities/address.dart';
import '../repositories/checkout_repository.dart';

class AddAddress {
  const AddAddress(this._repository);

  final CheckoutRepository _repository;

  Future<Address> call({required String label, required String details}) {
    if (label.trim().isEmpty) {
      throw const AppException('Veuillez donner un nom à cette adresse.');
    }
    if (details.trim().length < 5) {
      throw const AppException('Veuillez préciser l\'adresse complète.');
    }
    return _repository.addAddress(label: label.trim(), details: details.trim());
  }
}
