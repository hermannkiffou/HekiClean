import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/cart_providers.dart';
import '../widgets/item_quantity_tile.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final pricing = ref.watch(pricingProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(appText(context, 'Votre panier', 'Your cart')),
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: appText(
                context,
                'Votre panier est vide',
                'Your cart is empty',
              ),
              message: appText(
                context,
                'Ajoutez des vêtements depuis le catalogue pour commencer.',
                'Add garments from the catalog to get started.',
              ),
              actionLabel: appText(
                context,
                'Voir le catalogue',
                'Browse catalog',
              ),
              onAction: () => context.pop(),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                for (final line in cart.lines) ...[
                  ItemQuantityTile(
                    item: line.item,
                    quantity: line.quantity,
                    onAdd: () => ref.read(cartProvider.notifier).add(line.item),
                    onRemove: () =>
                        ref.read(cartProvider.notifier).remove(line.item),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 14),
                HekiCard(
                  child: Column(
                    children: [
                      SummaryRow(
                        label: appText(context, 'Sous-total', 'Subtotal'),
                        value: pricing.subtotal,
                      ),
                      SummaryRow(
                        label: appText(
                          context,
                          'Logistique (ramassage et livraison)',
                          'Pickup and delivery',
                        ),
                        value: pricing.logisticsFee,
                      ),
                      const Divider(height: 28),
                      SummaryRow(
                        label: appText(context, 'Total', 'Total'),
                        value: pricing.total,
                        emphasize: true,
                      ),
                    ],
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
                  label: appText(
                    context,
                    'Planifier le ramassage',
                    'Schedule pickup',
                  ),
                  icon: Icons.event_outlined,
                  onPressed: () => context.push(AppRoutes.schedule),
                ),
              ),
            ),
    );
  }
}
