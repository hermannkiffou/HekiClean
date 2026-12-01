import '../../../orders/domain/entities/order_status_notification.dart';
import '../repositories/admin_repository.dart';

/// Événements récents de toutes les commandes (paiements des clients).
class GetAdminOrderEvents {
  const GetAdminOrderEvents(this._repository);

  final AdminRepository _repository;

  Future<List<OrderStatusNotification>> call(DateTime since) =>
      _repository.getOrderEvents(since);
}
