import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/shop_providers.dart';

/// Panier de la boutique : sous-total, frais de livraison fixes et total.
class ShopCartPage extends ConsumerWidget {
  const ShopCartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(shopCartProvider);
    final deliveryFee = ref.watch(shopDeliveryFeeProvider);
    final total = cart.subtotal + (cart.isEmpty ? 0 : deliveryFee);

    return Scaffold(
      appBar: AppBar(title: Text(appText(context, 'Mon panier', 'My cart'))),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: appText(context, 'Panier vide', 'Empty cart'),
              message: appText(
                context,
                'Ajoutez des produits depuis la boutique.',
                'Add products from the shop.',
              ),
              actionLabel: appText(context, 'Voir la boutique', 'Browse shop'),
              onAction: () => context.go(AppRoutes.shop),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                for (final line in cart.lines) ...[
                  HekiCard(
                    padding: const EdgeInsets.all(14),
                    radius: 20,
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.goldSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.soap_outlined,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.product.name,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${formatFcfa(line.product.price)} × ${line.quantity}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton.outlined(
                              tooltip: appText(context, 'Retirer', 'Remove'),
                              icon: const Icon(Icons.remove_rounded, size: 20),
                              onPressed: () => ref
                                  .read(shopCartProvider.notifier)
                                  .remove(line.product),
                            ),
                            Text('${line.quantity}'),
                            IconButton.filled(
                              tooltip: appText(context, 'Ajouter', 'Add'),
                              icon: const Icon(Icons.add_rounded, size: 20),
                              onPressed: () => ref
                                  .read(shopCartProvider.notifier)
                                  .add(line.product),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 10),
                HekiCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appText(context, 'Récapitulatif', 'Summary'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      SummaryRow(
                        label: appText(context, 'Sous-total', 'Subtotal'),
                        value: cart.subtotal,
                      ),
                      SummaryRow(
                        label: appText(context, 'Livraison', 'Delivery'),
                        value: deliveryFee,
                      ),
                      const Divider(height: 20),
                      SummaryRow(
                        label: appText(context, 'Total', 'Total'),
                        value: total,
                        emphasize: true,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        appText(
                          context,
                          'La commande sera soumise à l’approbation de l’administration.',
                          'The order will be submitted for admin approval.',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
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
                  label: appText(context, 'Passer commande', 'Place order'),
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => context.push(AppRoutes.shopCheckout),
                ),
              ),
            ),
    );
  }
}
