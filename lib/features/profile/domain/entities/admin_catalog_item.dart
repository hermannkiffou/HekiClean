class AdminCatalogCategory {
  const AdminCatalogCategory({
    required this.id,
    required this.type,
    required this.name,
  });

  final String id;
  final String type;
  final String name;
}

class AdminCatalogItem {
  const AdminCatalogItem({
    required this.id,
    required this.categoryId,
    required this.categoryType,
    required this.code,
    required this.name,
    required this.price,
    required this.active,
    this.description,
    this.iconKey,
  });

  final String id;
  final String categoryId;
  final String categoryType;
  final String code;
  final String name;
  final int price;
  final bool active;
  final String? description;
  final String? iconKey;
}
