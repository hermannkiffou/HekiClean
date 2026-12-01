import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../../orders/domain/entities/laundry_order.dart';
import '../../../orders/domain/entities/order_status.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../orders/presentation/utils/order_status_ui.dart';
import '../../../shop/domain/entities/shop_entities.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../providers/admin_providers.dart';

/// Accueil du volet Administration : un point d'entrée par section.
class AdminHomePage extends ConsumerWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(adminOrdersProvider);
    final customers = ref.watch(adminCustomersProvider);
    final laundries = ref.watch(adminLaundriesProvider);
    final payments = ref.watch(adminPaymentsProvider);
    final catalog = ref.watch(adminCatalogItemsProvider);
    final shopOrders = ref.watch(shopAdminOrdersProvider);

    final pendingShop = shopOrders.valueOrNull
        ?.where((order) => order.status == ShopOrderStatus.pendingApproval)
        .length;

    final orderList = orders.valueOrNull;
    final pending = orderList
        ?.where((order) => order.status != OrderStatus.livre)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(appText(context, 'Administration', 'Administration')),
        actions: [
          const NotificationBell(),
          IconButton(
            tooltip: appText(context, 'Actualiser', 'Refresh'),
            onPressed: () {
              ref.invalidate(adminCatalogItemsProvider);
              ref.invalidate(adminOrdersProvider);
              ref.invalidate(adminCustomersProvider);
              ref.invalidate(adminLaundriesProvider);
              ref.invalidate(adminPaymentsProvider);
              ref.invalidate(shopAdminProductsProvider);
              ref.invalidate(shopAdminOrdersProvider);
              ref.invalidate(shopAdminEventsProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(adminCatalogItemsProvider);
          ref.invalidate(adminOrdersProvider);
          ref.invalidate(adminCustomersProvider);
          ref.invalidate(adminLaundriesProvider);
          ref.invalidate(adminPaymentsProvider);
          ref.invalidate(shopAdminProductsProvider);
          ref.invalidate(shopAdminOrdersProvider);
          ref.invalidate(shopAdminEventsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            AdminHeroCard(pendingOrders: pending),
            const SizedBox(height: 24),
            SectionTitle(title: appText(context, 'Gestion', 'Management')),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: width,
                      child: AdminSectionCard(
                        icon: Icons.checkroom_outlined,
                        title: appText(context, 'Articles', 'Items'),
                        value: catalog.valueOrNull == null
                            ? '…'
                            : appText(
                                context,
                                '${catalog.valueOrNull!.length} référencés',
                                '${catalog.valueOrNull!.length} listed',
                              ),
                        onTap: () => context.push(AppRoutes.adminCatalog),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: AdminSectionCard(
                        icon: Icons.receipt_long_outlined,
                        title: appText(context, 'Commandes', 'Orders'),
                        value: orderList == null
                            ? '…'
                            : appText(
                                context,
                                '${orderList.length} au total',
                                '${orderList.length} total',
                              ),
                        onTap: () => context.push(AppRoutes.adminOrders),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: AdminSectionCard(
                        icon: Icons.people_outline,
                        title: appText(context, 'Clients', 'Customers'),
                        value: customers.valueOrNull == null
                            ? '…'
                            : appText(
                                context,
                                '${customers.valueOrNull!.length} comptes',
                                '${customers.valueOrNull!.length} accounts',
                              ),
                        onTap: () => context.push(AppRoutes.adminCustomers),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: AdminSectionCard(
                        icon: Icons.local_laundry_service_outlined,
                        title: appText(
                          context,
                          'Blanchisseries',
                          'Laundry partners',
                        ),
                        value: laundries.valueOrNull == null
                            ? '…'
                            : appText(
                                context,
                                '${laundries.valueOrNull!.length} partenaires',
                                '${laundries.valueOrNull!.length} partners',
                              ),
                        onTap: () => context.push(AppRoutes.adminLaundries),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: AdminSectionCard(
                        icon: Icons.payments_outlined,
                        title: appText(context, 'Paiements', 'Payments'),
                        value: payments.valueOrNull == null
                            ? '…'
                            : appText(
                                context,
                                '${payments.valueOrNull!.length} encaissements',
                                '${payments.valueOrNull!.length} payments',
                              ),
                        onTap: () => context.push(AppRoutes.adminPayments),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: AdminSectionCard(
                        icon: Icons.shopping_bag_outlined,
                        title: appText(context, 'Boutique', 'Shop'),
                        value: pendingShop == null
                            ? '…'
                            : appText(
                                context,
                                pendingShop > 0
                                    ? '$pendingShop à approuver'
                                    : 'Aucune à approuver',
                                pendingShop > 0
                                    ? '$pendingShop to approve'
                                    : 'None to approve',
                              ),
                        onTap: () => context.push(AppRoutes.adminShop),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            SectionTitle(
              title: appText(context, 'Commandes par étape', 'Orders by stage'),
            ),
            const SizedBox(height: 12),
            AdminStatusOverview(orders: orderList),
          ],
        ),
      ),
    );
  }
}

class AdminHeroCard extends StatelessWidget {
  const AdminHeroCard({super.key, required this.pendingOrders});
  final int? pendingOrders;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pending = pendingOrders == null
        ? '…'
        : appText(
            context,
            '$pendingOrders commande${pendingOrders! > 1 ? 's' : ''} à suivre',
            '$pendingOrders order${pendingOrders! > 1 ? 's' : ''} in progress',
          );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appText(context, 'Espace administration', 'Admin workspace'),
            style: text.titleLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            appText(
              context,
              'Gérez le catalogue, les commandes, les clients et les partenaires Heki Clean.',
              'Manage the catalog, orders, customers and Heki Clean partners.',
            ),
            style: text.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.pending_actions, color: AppColors.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  pending,
                  style: text.titleSmall?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminSectionCard extends StatelessWidget {
  const AdminSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HekiCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, size: 42),
          const SizedBox(height: 12),
          Text(title, style: text.titleSmall),
          const SizedBox(height: 2),
          Text(value, style: text.bodySmall),
        ],
      ),
    );
  }
}

class AdminStatusOverview extends StatelessWidget {
  const AdminStatusOverview({super.key, required this.orders});
  final List<LaundryOrder>? orders;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final status in OrderStatus.values) ...[
          HekiCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            radius: 18,
            onTap: () =>
                context.push('${AppRoutes.adminOrders}?status=${status.name}'),
            child: Row(
              children: [
                Icon(status.icon, color: scheme.primary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(status.labelFor(context), style: text.titleSmall),
                ),
                Text(
                  orders == null
                      ? '…'
                      : '${orders!.where((order) => order.status == status).length}',
                  style: text.titleSmall,
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: scheme.outline),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
