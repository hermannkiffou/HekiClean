import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';

/// Boutique Heki Clean : catalogue des produits cosmétiques et d'hygiène.
class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key});

  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(shopProductsProvider);
    final cart = ref.watch(shopCartProvider);
    final categories = ref
        .watch(shopProductsProvider)
        .valueOrNull
        ?.map((product) => product.category)
        .toSet()
        .toList();
    categories?.sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(appText(context, 'Boutique', 'Shop')),
        actions: [
          IconButton(
            tooltip: appText(context, 'Mes commandes', 'My orders'),
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push(AppRoutes.shopOrders),
          ),
          IconButton(
            tooltip: appText(context, 'Panier', 'Cart'),
            icon: Badge(
              isLabelVisible: cart.itemCount > 0,
              label: Text('${cart.itemCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            onPressed: () => context.push(AppRoutes.shopCart),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.spa_outlined,
                    color: AppColors.gold,
                    size: 34,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appText(
                            context,
                            'Prenez soin de vous',
                            'Take care of yourself',
                          ),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          appText(
                            context,
                            'Cosmétiques et hygiène livrés avec vos commandes Heki Clean.',
                            'Cosmetics and hygiene products delivered with your Heki Clean orders.',
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                HekiPill(
                  label: appText(context, 'Tous', 'All'),
                  selected: _category == null,
                  onTap: () => setState(() => _category = null),
                ),
                for (final category in categories ?? const <String>[]) ...[
                  const SizedBox(width: 8),
                  HekiPill(
                    label: category,
                    selected: _category == category,
                    onTap: () => setState(() => _category = category),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AsyncValueView(
              value: products,
              data: (list) {
                final visible = _category == null
                    ? list
                    : list
                          .where((product) => product.category == _category)
                          .toList(growable: false);
                if (visible.isEmpty) {
                  return EmptyState(
                    icon: Icons.shopping_bag_outlined,
                    title: appText(context, 'Aucun produit', 'No products'),
                    message: appText(
                      context,
                      'Le catalogue sera bientôt disponible.',
                      'The catalogue will be available soon.',
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(shopProductsProvider);
                    await ref.read(shopProductsProvider.future);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Hauteur minimale garantie par cellule : avec un
                        // maxCrossAxisExtent fixe, les cartes débordaient en bas
                        // sur les écrans étroits (~188 px pour ~260 px de contenu).
                        const spacing = 12.0;
                        const minCellHeight = 272.0;
                        final columns = constraints.maxWidth >= 640 ? 3 : 2;
                        final cellWidth =
                            (constraints.maxWidth - spacing * (columns - 1)) /
                            columns;
                        return GridView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: spacing,
                                crossAxisSpacing: spacing,
                                childAspectRatio: cellWidth / minCellHeight,
                              ),
                          itemCount: visible.length,
                          itemBuilder: (context, index) =>
                              _ShopProductCard(product: visible[index]),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: HekiButton(
                  label:
                      '${appText(context, 'Voir le panier', 'View cart')} · ${cart.itemCount} ${appText(context, cart.itemCount > 1 ? 'articles' : 'article', cart.itemCount > 1 ? 'items' : 'item')} · ${formatFcfa(cart.subtotal)}',
                  icon: Icons.shopping_cart_outlined,
                  onPressed: () => context.push(AppRoutes.shopCart),
                ),
              ),
            ),
    );
  }
}

class _ShopProductCard extends ConsumerWidget {
  const _ShopProductCard({required this.product});

  final ShopProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(shopCartProvider);
    final quantity = cart.quantityOf(product);
    final text = Theme.of(context).textTheme;

    return HekiCard(
      padding: const EdgeInsets.all(12),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 80,
              width: double.infinity,
              child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                  ? Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _ProductPlaceholder(),
                    )
                  : const _ProductPlaceholder(),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.name,
            style: text.titleSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(product.category, style: text.labelSmall),
          if (product.description != null &&
              product.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              product.description!,
              style: text.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatFcfa(product.price),
                  style: text.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              if (!product.available)
                Text(
                  appText(context, 'Épuisé', 'Out of stock'),
                  style: text.labelSmall?.copyWith(color: AppColors.danger),
                )
              else if (quantity == 0)
                IconButton.filledTonal(
                  tooltip: appText(context, 'Ajouter', 'Add'),
                  icon: const Icon(Icons.add_rounded),
                  onPressed: () =>
                      ref.read(shopCartProvider.notifier).add(product),
                )
              else
                Row(
                  children: [
                    IconButton.outlined(
                      tooltip: appText(context, 'Retirer', 'Remove'),
                      icon: const Icon(Icons.remove_rounded, size: 20),
                      onPressed: () =>
                          ref.read(shopCartProvider.notifier).remove(product),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text('$quantity', style: text.titleSmall),
                    ),
                    IconButton.filled(
                      tooltip: appText(context, 'Ajouter', 'Add'),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      onPressed: () =>
                          ref.read(shopCartProvider.notifier).add(product),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductPlaceholder extends StatelessWidget {
  const _ProductPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.goldSoft,
      alignment: Alignment.center,
      child: Icon(
        Icons.soap_outlined,
        size: 42,
        color: AppColors.navy.withValues(alpha: 0.45),
      ),
    );
  }
}
