import '../../../cart/domain/entities/cart.dart';
import '../../../checkout/domain/entities/address.dart';
import 'order_status.dart';

class LaundryOrder {
  const LaundryOrder({
    required this.id,
    required this.lines,
    required this.status,
    required this.pickupDate,
    required this.pickupSlot,
    required this.deliveryDate,
    required this.deliverySlot,
    required this.address,
    required this.createdAt,
    required this.logisticsFee,
    required this.paymentLabel,
    this.paymentStatus = 'UNPAID',
    this.paidAmount = 0,
    this.balanceDue,
    this.customerName,
    this.customerPhone,
    this.laundryId,
    this.laundryName,
  });

  final String id;
  final List<CartLine> lines;
  final OrderStatus status;
  final DateTime pickupDate;
  final String pickupSlot;
  final DateTime deliveryDate;
  final String deliverySlot;
  final Address address;
  final DateTime createdAt;
  final int logisticsFee;
  final String paymentLabel;
  final String paymentStatus;
  final int paidAmount;
  final int? balanceDue;
  final String? customerName;
  final String? customerPhone;
  final String? laundryId;
  final String? laundryName;

  int get subtotal => lines.fold(0, (sum, line) => sum + line.total);

  int get total => subtotal + logisticsFee;

  int get remainingBalance =>
      balanceDue ?? (total - paidAmount).clamp(0, total).toInt();

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  bool get isDelivered => status == OrderStatus.livre;

  LaundryOrder copyWithStatus(OrderStatus nextStatus) => LaundryOrder(
    id: id,
    lines: lines,
    status: nextStatus,
    pickupDate: pickupDate,
    pickupSlot: pickupSlot,
    deliveryDate: deliveryDate,
    deliverySlot: deliverySlot,
    address: address,
    createdAt: createdAt,
    logisticsFee: logisticsFee,
    paymentLabel: paymentLabel,
    paymentStatus: paymentStatus,
    paidAmount: paidAmount,
    balanceDue: balanceDue,
    customerName: customerName,
    customerPhone: customerPhone,
    laundryId: laundryId,
    laundryName: laundryName,
  );
}
