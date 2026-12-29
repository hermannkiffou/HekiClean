import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/laundry_order.dart';
import '../providers/orders_providers.dart';
import '../utils/payment_status_ui.dart';
import '../utils/order_status_ui.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/localization/app_text.dart';

class OrderHistoryPage extends ConsumerWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(appText(context, 'Mes commandes', 'My orders')),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: appText(context, 'En cours', 'In progress')),
              Tab(text: appText(context, 'Terminées', 'Completed')),
              Tab(text: appText(context, 'Toutes', 'All')),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OrderList(value: orders, filter: _OrderFilter.active),
            _OrderList(value: orders, filter: _OrderFilter.completed),
            _OrderList(value: orders, filter: _OrderFilter.all),
          ],
        ),
      ),
    );
  }
}

enum _OrderFilter { all, active, completed }

class _OrderList extends StatelessWidget {
  const _OrderList({required this.value, required this.filter});
  final AsyncValue<List<LaundryOrder>> value;
  final _OrderFilter filter;

  @override
  Widget build(BuildContext context) => AsyncValueView(
    value: value,
    data: (orders) {
      final filtered = orders
          .where((order) {
            final completed =
                order.isDelivered && order.paymentStatus == 'PAID';
            return switch (filter) {
              _OrderFilter.all => true,
              _OrderFilter.active => !completed,
              _OrderFilter.completed => completed,
            };
          })
          .toList(growable: false);
      if (filtered.isEmpty) {
        final empty = switch (filter) {
          _OrderFilter.all => (
            appText(context, 'Aucune commande', 'No orders yet'),
            appText(
              context,
              'Vos commandes apparaîtront ici.',
              'Your orders will appear here.',
            ),
          ),
          _OrderFilter.active => (
            appText(
              context,
              'Aucune commande en cours',
              'No orders in progress',
            ),
            appText(
              context,
              'Vos commandes en cours apparaîtront ici.',
              'Your active orders will appear here.',
            ),
          ),
          _OrderFilter.completed => (
            appText(context, 'Aucune commande terminée', 'No completed orders'),
            appText(
              context,
              'Les commandes livrées et réglées apparaîtront ici.',
              'Delivered and fully paid orders will appear here.',
            ),
          ),
        };
        return EmptyState(
          icon: Icons.receipt_long_outlined,
          title: empty.$1,
          message: empty.$2,
          actionLabel: appText(context, 'Nouvelle commande', 'New order'),
          onAction: () => context.push(AppRoutes.catalog),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _OrderTile(order: filtered[i]),
      );
    },
  );
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final LaundryOrder order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final delivered = order.isDelivered;
    return HekiCard(
      onTap: () => context.push(AppRoutes.tracking(order.id)),
      child: Row(
        children: [
          IconBadge(icon: order.status.icon, size: 50, highlighted: !delivered),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${appText(context, 'Commande', 'Order')} ${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length)}',
                        style: text.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatShortDate(
                        order.createdAt,
                        languageCode: Localizations.localeOf(context)
                            .languageCode,
                      ),
                      style: text.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${order.itemCount} ${appText(context, order.itemCount > 1 ? 'articles' : 'article', order.itemCount > 1 ? 'items' : 'item')} · ${formatFcfa(order.total)}',
                  style: text.bodySmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (delivered ? AppColors.success : AppColors.gold)
                                  .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          order.status.labelFor(context),
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: sp(12),
                            fontWeight: FontWeight.w700,
                            color: delivered
                                ? AppColors.success
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    PaymentStatusBadge(status: order.paymentStatus),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
