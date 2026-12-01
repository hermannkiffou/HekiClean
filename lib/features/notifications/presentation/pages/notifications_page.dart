import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../orders/domain/entities/order_status_notification.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../orders/presentation/utils/order_status_ui.dart';
import '../../../shop/domain/entities/shop_entities.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../shop/presentation/utils/shop_status_ui.dart';
import '../providers/notification_providers.dart';

/// Centre de notifications : étapes et paiements des commandes.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  late final NotificationReadController _readController;

  @override
  void initState() {
    super.initState();
    _readController = ref.read(notificationReadProvider.notifier);
  }

  @override
  void dispose() {
    // Quitter la page vaut lecture : le badge de la cloche se vide.
    _readController.markAllRead();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(notificationsProvider);
    ref.invalidate(adminOrdersProvider);
    ref.invalidate(ordersProvider);
    ref.invalidate(shopOrdersProvider);
    ref.invalidate(shopAdminOrdersProvider);
    ref.invalidate(shopClientEventsProvider);
    ref.invalidate(shopAdminEventsProvider);
    try {
      await ref.read(currentNotificationsProvider.future);
    } catch (_) {
      // L'erreur est déjà affichée par AsyncValueView.
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authControllerProvider)?.isAdmin ?? false;
    final notifications = ref.watch(currentNotificationsProvider);
    final lastRead = ref.watch(notificationReadProvider);

    // Commandes terminées : une fois leurs notifications lues, elles
    // disparaissent du centre de notifications.
    final orders = isAdmin
        ? ref.watch(adminOrdersProvider)
        : ref.watch(ordersProvider);
    final shopOrders = isAdmin
        ? ref.watch(shopAdminOrdersProvider)
        : ref.watch(shopOrdersProvider);
    final finishedOrderIds = <String>{
      ...orders.valueOrNull
              ?.where((order) => order.isDelivered)
              .map((order) => order.id) ??
          const <String>{},
      ...shopOrders.valueOrNull
              ?.where((order) => order.status == ShopOrderStatus.delivered)
              .map((order) => order.id) ??
          const <String>{},
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(appText(context, 'Notifications', 'Notifications')),
        actions: [
          IconButton(
            tooltip: appText(context, 'Actualiser', 'Refresh'),
            onPressed: () => ref.invalidate(notificationsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: AsyncValueView(
        value: notifications,
        data: (items) {
          final visible = items
              .where((notification) {
                final orderFinished = finishedOrderIds.contains(
                  notification.orderId,
                );
                final alreadyRead = !notification.occurredAt.isAfter(lastRead);
                return !(orderFinished && alreadyRead);
              })
              .toList(growable: false);

          if (visible.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.6,
                    child: EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: appText(
                        context,
                        'Aucune notification',
                        'No notifications',
                      ),
                      message: isAdmin
                          ? appText(
                              context,
                              'Les nouvelles commandes apparaîtront ici jusqu’à leur livraison.',
                              'New orders will appear here until they are delivered.',
                            )
                          : appText(
                              context,
                              'Dès que votre commande avance, vous serez prévenu ici.',
                              'You will be notified here as soon as your order moves forward.',
                            ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: visible.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      appText(
                        context,
                        isAdmin
                            ? 'Nouvelles commandes et avancement du suivi.'
                            : 'Suivez chaque étape de vos commandes.',
                        isAdmin
                            ? 'New orders and tracking progress.'
                            : 'Follow every step of your orders.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                final notification = visible[index - 1];
                return _NotificationTile(notification: notification);
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends ConsumerStatefulWidget {
  const _NotificationTile({required this.notification});

  final OrderStatusNotification notification;

  @override
  ConsumerState<_NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends ConsumerState<_NotificationTile> {
  /// Lecture optimiste : la surbrillance s'éteint dès le clic, sans attendre
  /// le retour de la navigation ni le prochain rafraîchissement.
  bool _readOnTap = false;

  @override
  Widget build(BuildContext context) {
    final notification = widget.notification;
    final lastRead = ref.watch(notificationReadProvider);
    final unread = !_readOnTap && notification.occurredAt.isAfter(lastRead);
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = notification.status;
    final isShop = notification.isShop;
    final shopStatus = ShopOrderStatus.fromBackend(
      notification.shopStatus ?? '',
    );
    final locale = Localizations.localeOf(context).languageCode;
    final english = locale == 'en';
    final isPayment = notification.isPayment;
    final isNewOrder = notification.isNewOrder;
    final isAdmin = ref.watch(authControllerProvider)?.isAdmin ?? false;
    final accent = isDark ? AppColors.gold : AppColors.navy;

    final icon = isPayment
        ? Icons.payments_outlined
        : isNewOrder
        ? Icons.shopping_bag_outlined
        : (isShop ? shopStatusIcon(shopStatus) : status.icon);

    final title = isNewOrder
        ? isShop
              ? appText(context, 'Nouvelle commande boutique', 'New shop order')
              : appText(context, 'Nouvelle commande', 'New order')
        : isPayment
        ? isAdmin
              ? isShop
                    ? appText(
                        context,
                        'Paiement boutique reçu',
                        'Shop payment received',
                      )
                    : appText(
                        context,
                        'Paiement client reçu',
                        'Customer payment received',
                      )
              : appText(context, 'Paiement enregistré', 'Payment received')
        : isShop
        ? appText(context, shopStatus.labelFr, shopStatus.labelEn)
        : status.labelFor(context);

    final description = isNewOrder
        ? '${notification.customerName ?? appText(context, 'Client', 'Customer')} · ${formatFcfa(notification.totalXof ?? 0)}'
        : isPayment
        ? (notification.note ??
              (isShop
                  ? shopStatusDescription(shopStatus, english: english)
                  : status.descriptionFor(context)))
        : isShop
        ? shopStatusDescription(shopStatus, english: english)
        : status.descriptionFor(context);

    return HekiCard(
      onTap: () {
        if (!_readOnTap) setState(() => _readOnTap = true);
        ref
            .read(notificationReadProvider.notifier)
            .markReadUpTo(notification.occurredAt);
        if (isShop) {
          if (isAdmin) {
            context.push(
              '${AppRoutes.adminShop}?focus=${notification.orderId}',
            );
          } else {
            context.push(AppRoutes.shopTracking(notification.orderId));
          }
        } else if (isNewOrder) {
          context.push(
            '${AppRoutes.adminOrders}?status=${notification.status.name}'
            '&focus=${notification.orderId}',
          );
        } else if (isAdmin) {
          // Un administrateur ouvre toujours la fiche de gestion, jamais le
          // suivi client (qui ne contient pas ses commandes).
          context.push(
            '${AppRoutes.adminOrders}?focus=${notification.orderId}',
          );
        } else {
          context.push(AppRoutes.tracking(notification.orderId));
        }
      },
      radius: 22,
      padding: const EdgeInsets.all(14),
      color: unread
          ? (isDark ? AppColors.darkSurfaceHigh : AppColors.goldSoft)
          : null,
      borderColor: unread ? AppColors.gold : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, size: 44, highlighted: unread),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${appText(context, 'Commande', 'Order')} #${formatShortId(notification.orderId)}',
                        style: text.titleSmall?.copyWith(
                          fontWeight: unread ? FontWeight.w800 : null,
                        ),
                      ),
                    ),
                    if (unread) const _NewBadge(),
                  ],
                ),
                const SizedBox(height: 2),
                Text(title, style: text.labelLarge?.copyWith(color: accent)),
                const SizedBox(height: 3),
                Text(description, style: text.bodySmall),
                const SizedBox(height: 6),
                Text(
                  '${formatShortDate(notification.occurredAt, languageCode: locale)} · ${formatTime(notification.occurredAt)}',
                  style: text.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Icon(Icons.chevron_right, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Petite étiquette dorée qui distingue une notification non lue.
class _NewBadge extends StatelessWidget {
  const _NewBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        appText(context, 'Nouveau', 'New'),
        style: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 10,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
