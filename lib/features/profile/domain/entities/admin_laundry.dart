class AdminLaundry {
  const AdminLaundry({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.active,
    this.contactName,
    this.notes,
  });

  final String id;
  final String name;
  final String phone;
  final String address;
  final String? contactName;
  final String? notes;
  final bool active;
}
