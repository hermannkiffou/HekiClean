class AdminPayment {
  const AdminPayment({
    required this.orderId,
    required this.customerName,
    required this.customerPhone,
    required this.method,
    required this.total,
    required this.paidAmount,
    required this.balanceDue,
    required this.status,
  });

  final String orderId;
  final String customerName;
  final String customerPhone;
  final String? method;
  final int total;
  final int paidAmount;
  final int balanceDue;
  final String status;
}
