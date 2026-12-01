enum PaymentKind { mobileMoney, cash }

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.label,
    required this.kind,
  });

  final String id;
  final String label;
  final PaymentKind kind;
}
