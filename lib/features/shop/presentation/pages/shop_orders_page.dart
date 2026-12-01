import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/shop_providers.dart';
import '../utils/shop_status_ui.dart';

/// Liste des commandes boutique du client connecté.
class ShopOrdersPage extends ConsumerWidget {
  const ShopOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(shopOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText(context, 'Mes commandes boutique', 'My shop orders'),
        ),
        actions: [
          IconButton(
            tooltip: appText(context, 'Actualiser', 'Refresh'),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(shopOrdersProvider),
          ),
        ],
      ),
      body: AsyncValueView(
        value: orders,
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: appText(context, 'Aucune commande', 'No orders'),
              message: appText(
                context,
                'Vos commandes de la boutique apparaîtront ici.',
                'Your shop orders will appear here.',
              ),
              actionLabel: appText(context, 'Voir la boutique', 'Browse shop'),
              onAction: () => context.go(AppRoutes.shop),
            );
          }
          final english = Localizations.localeOf(context).languageCode == 'en';
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(shopOrdersProvider);
              await ref.read(shopOrdersProvider.future);
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final order = list[index];
                return HekiCard(
                  onTap: () => context.push(AppRoutes.shopTracking(order.id)),
                  padding: const EdgeInsets.all(14),
                  radius: 20,
                  child: Row(
                    children: [
                      IconBadge(icon: shopStatusIcon(order.status), size: 46),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '#${formatShortId(order.id)}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              shopStatusLabel(order.status, english: english),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatFcfa(order.total),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formatShortDate(
                              order.createdAt,
                              languageCode: english ? 'en' : 'fr',
                            ),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
