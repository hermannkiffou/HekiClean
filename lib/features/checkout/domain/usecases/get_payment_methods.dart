import '../entities/payment_method.dart';
import '../repositories/checkout_repository.dart';

class GetPaymentMethods {
  const GetPaymentMethods(this._repository);

  final CheckoutRepository _repository;

  Future<List<PaymentMethod>> call() => _repository.getPaymentMethods();
}
