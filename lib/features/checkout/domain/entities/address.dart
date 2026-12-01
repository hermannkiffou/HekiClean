class Address {
  const Address({
    required this.id,
    required this.label,
    required this.details,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String details;
  final bool isDefault;
}
