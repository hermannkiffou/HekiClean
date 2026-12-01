import '../../../../core/error/app_exception.dart';
import '../entities/laundry_order.dart';
import '../entities/new_order_request.dart';
import '../repositories/orders_repository.dart';

class PlaceOrder {
  const PlaceOrder(this._repository);

  final OrdersRepository _repository;

  Future<LaundryOrder> call(NewOrderRequest request) {
    if (request.lines.isEmpty) {
      throw const AppException('Votre panier est vide.');
    }
    if (!request.deliveryDate.isAfter(request.pickupDate)) {
      throw const AppException(
        'La livraison doit avoir lieu après le ramassage.',
      );
    }
    return _repository.placeOrder(request);
  }
}
