import '../entities/address.dart';
import '../repositories/checkout_repository.dart';

class GetAddresses {
  const GetAddresses(this._repository);

  final CheckoutRepository _repository;

  Future<List<Address>> call() => _repository.getAddresses();
}
