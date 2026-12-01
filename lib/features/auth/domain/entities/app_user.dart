class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    this.role = 'CUSTOMER',
  });

  final String id;
  final String name;
  final String phone;
  final String role;

  bool get isAdmin => role == 'ADMIN';

  String get firstName {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '' : trimmed.split(' ').first;
  }

  String get initial =>
      name.trim().isEmpty ? 'H' : name.trim()[0].toUpperCase();
}
