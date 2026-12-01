enum ServiceType { lavage, repassage, pressing, nettoyageSec, lingeDeMaison }

class ServiceCategory {
  const ServiceCategory({
    required this.type,
    required this.name,
    required this.description,
    required this.iconKey,
  });

  final ServiceType type;
  final String name;
  final String description;

  /// Clé symbolique de l'icône : la couche présentation la traduit en IconData.
  final String iconKey;
}
