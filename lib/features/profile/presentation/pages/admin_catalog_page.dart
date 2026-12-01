import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/entities/admin_catalog_item.dart';
import '../providers/admin_providers.dart';
import 'admin_common.dart';

class AdminCatalogPage extends StatelessWidget {
  const AdminCatalogPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(appText(context, 'Articles', 'Items'))),
    body: const AdminCatalogView(),
  );
}

class AdminCatalogView extends ConsumerWidget {
  const AdminCatalogView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: HekiButton(
          label: appText(context, 'Ajouter un article', 'Add an item'),
          icon: Icons.add,
          onPressed: () => _editCatalogItem(context, ref),
        ),
      ),
      Expanded(
        child: AsyncValueView(
          value: ref.watch(adminCatalogItemsProvider),
          data: (items) => items.isEmpty
              ? EmptyState(
                  icon: Icons.checkroom_outlined,
                  title: appText(context, 'Aucun article', 'No items yet'),
                  message: appText(
                    context,
                    'Ajoutez les articles proposés par votre pressing.',
                    'Add the items offered by your laundry service.',
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(adminCatalogItemsProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _CatalogItemCard(
                      item: items[index],
                      onEdit: () =>
                          _editCatalogItem(context, ref, items[index]),
                    ),
                  ),
                ),
        ),
      ),
    ],
  );
}

class _CatalogItemCard extends StatelessWidget {
  const _CatalogItemCard({required this.item, required this.onEdit});
  final AdminCatalogItem item;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => HekiCard(
    child: Row(
      children: [
        const IconBadge(icon: Icons.checkroom_outlined, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizedCatalogLabel(context, item.name),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                '${formatFcfa(item.price)} · ${item.active ? appText(context, 'Actif', 'Active') : appText(context, 'Masqué', 'Hidden')}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onEdit,
          tooltip: appText(context, 'Modifier', 'Edit'),
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    ),
  );
}

Future<void> _editCatalogItem(
  BuildContext context,
  WidgetRef ref, [
  AdminCatalogItem? item,
]) async {
  try {
    final categories = await ref.read(adminCatalogCategoriesProvider.future);
    if (!context.mounted) return;
    if (categories.isEmpty) {
      await showAdminMessage(
        context,
        appText(context, 'Catégories indisponibles', 'Categories unavailable'),
        appText(
          context,
          'Ajoutez d’abord une catégorie au catalogue.',
          'Add a catalog category first.',
        ),
      );
      return;
    }
    final input = await showDialog<_CatalogItemInput>(
      context: context,
      builder: (_) => _CatalogItemDialog(categories: categories, item: item),
    );
    if (input == null || !context.mounted) return;
    await ref.read(saveAdminCatalogItemProvider)(
      id: item?.id,
      categoryId: input.categoryId,
      code: input.code,
      name: input.name,
      description: input.description,
      iconKey: input.iconKey,
      price: input.price,
      active: input.active,
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (context.mounted) {
      ref.invalidate(adminCatalogItemsProvider);
      ref.invalidate(itemsProvider);
    }
  } on AppException catch (error) {
    if (context.mounted) {
      await showAdminMessage(
        context,
        appText(context, 'Article non enregistré', 'Item not saved'),
        error.message,
      );
    }
  }
}

class _CatalogItemInput {
  const _CatalogItemInput(
    this.categoryId,
    this.code,
    this.name,
    this.description,
    this.iconKey,
    this.price,
    this.active,
  );
  final String categoryId;
  final String code;
  final String name;
  final String? description;
  final String? iconKey;
  final int price;
  final bool active;
}

class _CatalogItemDialog extends StatefulWidget {
  const _CatalogItemDialog({required this.categories, this.item});
  final List<AdminCatalogCategory> categories;
  final AdminCatalogItem? item;

  @override
  State<_CatalogItemDialog> createState() => _CatalogItemDialogState();
}

class _CatalogItemDialogState extends State<_CatalogItemDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.item?.name,
  );
  late final TextEditingController _code = TextEditingController(
    text: widget.item?.code,
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.item?.price.toString(),
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.item?.description,
  );
  late String _categoryId;
  bool _active = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // La catégorie enregistrée peut avoir disparu de la liste : on retombe
    // alors sur la première catégorie pour éviter l'assertion du menu.
    final itemCategory = widget.item?.categoryId;
    _categoryId =
        itemCategory != null &&
            widget.categories.any((category) => category.id == itemCategory)
        ? itemCategory
        : widget.categories.first.id;
    _active = widget.item?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    final price = int.tryParse(_price.text.trim());
    if (_name.text.trim().isEmpty ||
        _code.text.trim().isEmpty ||
        price == null ||
        price < 0) {
      setState(
        () => _error = appText(
          context,
          'Saisissez un nom, un code et un prix valides.',
          'Enter a name, code and valid price.',
        ),
      );
      return;
    }
    Navigator.of(context).pop(
      _CatalogItemInput(
        _categoryId,
        _code.text.trim(),
        _name.text.trim(),
        _description.text.trim(),
        widget.item?.iconKey ?? 'shirt',
        price,
        _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      appText(
        context,
        widget.item == null ? 'Nouvel article' : 'Modifier l’article',
        widget.item == null ? 'New item' : 'Edit item',
      ),
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: appText(context, 'Nom', 'Name'),
            ),
          ),
          TextField(
            controller: _code,
            decoration: InputDecoration(
              labelText: appText(context, 'Code unique', 'Unique code'),
            ),
          ),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: appText(context, 'Prix (FCFA)', 'Price (FCFA)'),
            ),
          ),
          TextField(
            controller: _description,
            decoration: InputDecoration(
              labelText: appText(context, 'Description', 'Description'),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: InputDecoration(
              labelText: appText(context, 'Catégorie', 'Category'),
            ),
            items: [
              for (final category in widget.categories)
                DropdownMenuItem(
                  value: category.id,
                  child: Text(localizedCatalogLabel(context, category.name)),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _categoryId = value);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _active,
            onChanged: (value) => setState(() => _active = value),
            title: Text(
              appText(context, 'Visible au client', 'Visible to customers'),
            ),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(appText(context, 'Annuler', 'Cancel')),
      ),
      FilledButton(
        onPressed: _save,
        child: Text(appText(context, 'Enregistrer', 'Save')),
      ),
    ],
  );
}
