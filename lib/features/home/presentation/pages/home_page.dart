import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../orders/presentation/utils/payment_status_ui.dart';
import '../../../orders/presentation/utils/order_status_ui.dart';
import '../widgets/service_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final user = ref.watch(authControllerProvider);
    final orders = ref.watch(ordersProvider);
    final categories = ref.watch(categoriesProvider);
    final firstName = user?.firstName ?? '';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        firstName.isEmpty
                            ? appText(context, 'Bonjour', 'Hello')
                            : '${appText(context, 'Bonjour', 'Hello')}, $firstName',
                        style: text.bodyMedium,
                      ),
                      Text(
                        appText(
                          context,
                          'Linge propre,\nsans effort.',
                          'Clean laundry,\nwithout effort.',
                        ),
                        style: text.headlineMedium,
                      ),
                    ],
                  ),
                ),
                const NotificationBell(),
              ],
            ),
            const SizedBox(height: 22),

            // Bannière ramassage & livraison à domicile
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    appText(
                      context,
                      'Ramassage & livraison',
                      'Pickup & delivery',
                    ),
                    onDark: true,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    appText(
                      context,
                      'On vient chercher votre linge, on vous le rapporte.',
                      'We pick up your laundry and bring it back.',
                    ),
                    style: text.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appText(
                      context,
                      'Ne vous déplacez plus : un coursier passe chez vous et vous livre après le lavage.',
                      'Stay home: our courier picks up your laundry and delivers it after cleaning.',
                    ),
                    style: text.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 18),
                  HekiButton(
                    label: appText(context, 'Nouvelle commande', 'New order'),
                    icon: Icons.add,
                    variant: HekiButtonVariant.gold,
                    expanded: false,
                    onPressed: () {
                      ref.read(serviceFilterProvider.notifier).select(null);
                      context.push(AppRoutes.catalog);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),
            SectionTitle(
              title: appText(context, 'Nos services', 'Our services'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: categories.when(
                data: (list) => ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => ServiceCard(
                    category: list[i],
                    index: i,
                    onTap: () {
                      ref
                          .read(serviceFilterProvider.notifier)
                          .select(list[i].type);
                      context.push(AppRoutes.catalog);
                    },
                  ),
                ),
                loading: () => const Center(child: HekiLoader(size: 54)),
                error: (e, _) => Center(child: Text('$e')),
              ),
            ),

            // Les commandes en cours apparaissent après les services.
            ...orders.maybeWhen(
              data: (allOrders) {
                final visibleOrders = allOrders
                    .where(
                      (order) =>
                          !(order.isDelivered && order.paymentStatus == 'PAID'),
                    )
                    .toList(growable: false);
                if (visibleOrders.isEmpty) return <Widget>[];
                return <Widget>[
                  const SizedBox(height: 28),
                  SectionTitle(
                    title: appText(
                      context,
                      'Commandes en cours',
                      'Active orders',
                    ),
                    action: appText(context, 'Voir tout', 'See all'),
                    onAction: () => context.go(AppRoutes.orders),
                  ),
                  const SizedBox(height: 12),
                  for (final order in visibleOrders) ...[
                    HekiCard(
                      onTap: () => context.push(AppRoutes.tracking(order.id)),
                      child: Row(
                        children: [
                          IconBadge(
                            icon: order.status.icon,
                            size: 50,
                            highlighted: !order.isDelivered,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${appText(context, 'Commande', 'Order')} ${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length)}',
                                  style: text.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  order.status.labelFor(context),
                                  style: text.bodySmall,
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: PaymentStatusBadge(
                                    status: order.paymentStatus,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: scheme.onSurface),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ];
              },
              orElse: () => <Widget>[],
            ),
          ],
        ),
      ),
    );
  }
}
