import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../../cart/presentation/widgets/item_quantity_tile.dart';
import '../providers/catalog_providers.dart';

class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final filter = ref.watch(serviceFilterProvider);
    final items = ref.watch(filteredItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText(context, 'Choisir vos articles', 'Choose your items'),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                HekiPill(
                  label: appText(context, 'Tous', 'All'),
                  selected: filter == null,
                  onTap: () =>
                      ref.read(serviceFilterProvider.notifier).select(null),
                ),
                for (final category in categories) ...[
                  const SizedBox(width: 8),
                  HekiPill(
                    label: localizedCatalogLabel(context, category.name),
                    selected: filter == category.type,
                    onTap: () => ref
                        .read(serviceFilterProvider.notifier)
                        .select(category.type),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AsyncValueView(
              value: items,
              data: (list) => ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final item = list[i];
                  return ItemQuantityTile(
                    item: item,
                    quantity: cart.quantityOf(item),
                    onAdd: () => ref.read(cartProvider.notifier).add(item),
                    onRemove: () =>
                        ref.read(cartProvider.notifier).remove(item),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: HekiButton(
                  label:
                      '${appText(context, 'Voir le panier', 'View cart')} · ${cart.itemCount} ${appText(context, cart.itemCount > 1 ? 'articles' : 'article', cart.itemCount > 1 ? 'items' : 'item')} · ${formatFcfa(cart.subtotal)}',
                  icon: Icons.shopping_bag_outlined,
                  onPressed: () => context.push(AppRoutes.cart),
                ),
              ),
            ),
    );
  }
}
