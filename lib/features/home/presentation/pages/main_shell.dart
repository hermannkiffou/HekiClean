import 'dart:collection';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../orders/domain/entities/order_status.dart';
import '../../../orders/domain/entities/order_status_notification.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../orders/presentation/utils/order_status_ui.dart';
import '../../../shop/domain/entities/shop_entities.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../shop/presentation/utils/shop_status_ui.dart';

/// Coquille avec la barre de navigation « bulles » (Accueil, Commandes, Profil).
///
/// Elle surveille aussi les étapes validées par l'administration : dès qu'une
/// nouvelle étape apparaît, une fenêtre informe le client et le badge de la
/// cloche est mis à jour.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell>
    with WidgetsBindingObserver {
  final Set<String> _seenIds = <String>{};
  final Queue<OrderStatusNotification> _pending = Queue();
  String? _userId;
  bool _initialized = false;
  bool _showingNotification = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(currentNotificationsProvider).whenData(_receiveNotifications);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(ordersProvider);
      ref.invalidate(adminOrdersProvider);
      ref.invalidate(adminOrderEventsProvider);
      ref.invalidate(notificationsProvider);
      ref.invalidate(shopOrdersProvider);
      ref.invalidate(shopAdminOrdersProvider);
      ref.invalidate(shopClientEventsProvider);
      ref.invalidate(shopAdminEventsProvider);
    }
  }

  void _receiveNotifications(List<OrderStatusNotification> notifications) {
    final userId = ref.read(authControllerProvider)?.id;
    if (userId != _userId) {
      _userId = userId;
      _initialized = false;
      _seenIds.clear();
      _pending.clear();
    }

    // Premier chargement : on mémorise l'historique sans afficher de fenêtre.
    if (!_initialized) {
      _initialized = true;
      for (final notification in notifications) {
        _seenIds.add(notification.id);
      }
      return;
    }

    final fresh =
        notifications
            .where((notification) => !_seenIds.contains(notification.id))
            .toList()
          ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    if (fresh.isEmpty) return;

    for (final notification in fresh) {
      _seenIds.add(notification.id);
      _pending.add(notification);
    }

    // La commande a bougé : on rafraîchit son suivi.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final isAdmin = ref.read(authControllerProvider)?.isAdmin ?? false;
      if (fresh.any((notification) => notification.isShop)) {
        ref.invalidate(shopOrdersProvider);
        ref.invalidate(shopAdminOrdersProvider);
        if (isAdmin) {
          ref.invalidate(shopAdminEventsProvider);
        } else {
          ref.invalidate(shopClientEventsProvider);
        }
      }
      if (fresh.any((notification) => !notification.isShop)) {
        if (fresh.any((notification) => notification.isNewOrder)) {
          ref.invalidate(adminOrdersProvider);
        } else if (isAdmin &&
            fresh.any((notification) => notification.isPayment)) {
          ref.invalidate(adminOrderEventsProvider);
          ref.invalidate(adminOrdersProvider);
        } else {
          ref.invalidate(ordersProvider);
        }
      }
    });
    _showNextNotification();
  }

  void _showNextNotification() {
    if (_showingNotification || _pending.isEmpty || !mounted) return;
    _showingNotification = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _pending.isEmpty) {
        _showingNotification = false;
        return;
      }

      final notification = _pending.removeFirst();
      final isAdmin = ref.read(authControllerProvider)?.isAdmin ?? false;
      final isShop = notification.isShop;
      final isNewOrder = notification.isNewOrder;
      final isPayment = notification.isPayment;
      final shopStatus = ShopOrderStatus.fromBackend(
        notification.shopStatus ?? '',
      );
      final status = notification.status;
      final shopProgressValue = shopProgress(shopStatus);
      final step = isShop
          ? shopProgressValue.step
          : OrderStatus.values.indexOf(status) + 1;
      final total = isShop
          ? shopProgressValue.total
          : OrderStatus.values.length;
      final orderLabel =
          '${appText(context, 'Commande', 'Order')} #${formatShortId(notification.orderId)}';

      final IconData icon;
      if (isNewOrder) {
        icon = Icons.shopping_bag_outlined;
      } else if (isPayment) {
        icon = Icons.payments_outlined;
      } else {
        icon = isShop ? shopStatusIcon(shopStatus) : status.icon;
      }

      final openOrder = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.gold,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.ink, size: 28),
          ),
          title: Text(
            _notificationTitle(
              context,
              isShop: isShop,
              isNewOrder: isNewOrder,
              isPayment: isPayment,
              isAdmin: isAdmin,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: isShop
                ? _shopDialogContent(
                    context,
                    notification: notification,
                    shopStatus: shopStatus,
                    isNewOrder: isNewOrder,
                    isPayment: isPayment,
                    orderLabel: orderLabel,
                    step: step,
                    total: total,
                  )
                : [
                    if (isNewOrder) ...[
                      Text(
                        notification.customerName ??
                            appText(context, 'Nouveau client', 'New customer'),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$orderLabel · ${formatFcfa(notification.totalXof ?? 0)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        appText(
                          context,
                          'Une commande vient d’être passée. Ouvrez-la pour la suivre et l’assigner.',
                          'An order has just been placed. Open it to track and assign it.',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ] else if (isPayment) ...[
                      Text(
                        orderLabel,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notification.note ??
                            appText(
                              context,
                              'Votre paiement a bien été enregistré.',
                              'Your payment has been recorded.',
                            ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ] else ...[
                      Text(
                        '$orderLabel : '
                        '${appText(context, 'vous êtes maintenant à l’étape', 'you are now at step')} '
                        '« ${status.labelFor(context)} ».',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        status.descriptionFor(context),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      _progressBar(context, step, total),
                    ],
                  ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(appText(context, 'Fermer', 'Close')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(appText(context, 'Voir la commande', 'View order')),
            ),
          ],
        ),
      );

      _showingNotification = false;
      if (!mounted) return;
      await ref
          .read(notificationReadProvider.notifier)
          .markReadUpTo(notification.occurredAt);
      if (openOrder == true && mounted) {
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
            '${AppRoutes.adminOrders}?status=${status.name}'
            '&focus=${notification.orderId}',
          );
        } else if (isAdmin) {
          context.push(
            '${AppRoutes.adminOrders}?focus=${notification.orderId}',
          );
        } else {
          context.push(AppRoutes.tracking(notification.orderId));
        }
      }
      _showNextNotification();
    });
  }

  String _notificationTitle(
    BuildContext context, {
    required bool isShop,
    required bool isNewOrder,
    required bool isPayment,
    required bool isAdmin,
  }) {
    if (isNewOrder) {
      return isShop
          ? appText(context, 'Nouvelle commande boutique', 'New shop order')
          : appText(context, 'Nouvelle commande', 'New order');
    }
    if (isPayment) {
      if (isShop) {
        return isAdmin
            ? appText(
                context,
                'Paiement boutique reçu',
                'Shop payment received',
              )
            : appText(context, 'Paiement enregistré', 'Payment recorded');
      }
      return isAdmin
          ? appText(
              context,
              'Paiement client reçu',
              'Customer payment received',
            )
          : appText(context, 'Paiement enregistré', 'Payment recorded');
    }
    return isShop
        ? appText(
            context,
            'Votre commande boutique avance',
            'Your shop order moves on',
          )
        : appText(context, 'Votre commande avance', 'Your order moves on');
  }

  List<Widget> _shopDialogContent(
    BuildContext context, {
    required OrderStatusNotification notification,
    required ShopOrderStatus shopStatus,
    required bool isNewOrder,
    required bool isPayment,
    required String orderLabel,
    required int step,
    required int total,
  }) {
    final text = Theme.of(context).textTheme;
    if (isNewOrder) {
      return [
        Text(
          notification.customerName ??
              appText(context, 'Nouveau client', 'New customer'),
          style: text.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          '$orderLabel · ${formatFcfa(notification.totalXof ?? 0)}',
          style: text.bodyMedium,
        ),
        const SizedBox(height: 8),
        Text(
          appText(
            context,
            'Une commande boutique vient d’être passée. Ouvrez-la pour la suivre et l’approuver.',
            'A shop order has just been placed. Open it to track and approve it.',
          ),
          style: text.bodySmall,
        ),
      ];
    }
    if (isPayment) {
      return [
        Text(orderLabel, style: text.titleSmall),
        const SizedBox(height: 8),
        Text(
          notification.note ??
              appText(
                context,
                'Votre paiement a bien été enregistré.',
                'Your payment has been recorded.',
              ),
          style: text.bodySmall,
        ),
      ];
    }
    final english = Localizations.localeOf(context).languageCode == 'en';
    return [
      Text(
        '$orderLabel : '
        '${appText(context, 'vous êtes maintenant à l’étape', 'you are now at step')} '
        '« ${shopStatusLabel(shopStatus, english: english)} ».',
      ),
      const SizedBox(height: 8),
      Text(
        shopStatusDescription(shopStatus, english: english),
        style: text.bodySmall,
      ),
      const SizedBox(height: 16),
      _progressBar(context, step, total),
    ];
  }

  Widget _progressBar(BuildContext context, int step, int total) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: LinearProgressIndicator(
          value: step / total,
          minHeight: 8,
          backgroundColor: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest,
          valueColor: const AlwaysStoppedAnimation(AppColors.gold),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        '${appText(context, 'Étape', 'Step')} $step / $total',
        style: Theme.of(context).textTheme.labelSmall,
      ),
    ],
  );

  static const _tabs = [
    AppRoutes.home,
    AppRoutes.orders,
    AppRoutes.shop,
    AppRoutes.profile,
  ];

  int _indexFor(String location) {
    if (location.startsWith(AppRoutes.orders)) return 1;
    if (location.startsWith(AppRoutes.shop)) return 2;
    if (location.startsWith(AppRoutes.profile)) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    // Initialise tôt l'état de lecture pour que le dernier passage enregistré
    // soit restauré avant l'arrivée des premiers dialogues.
    ref.watch(notificationReadProvider);

    ref.listen<AsyncValue<List<OrderStatusNotification>>>(
      currentNotificationsProvider,
      (_, next) => next.whenData(_receiveNotifications),
    );

    final location = GoRouterState.of(context).uri.toString();
    final items = [
      BubbleNavItem(
        label: appText(context, 'Accueil', 'Home'),
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      BubbleNavItem(
        label: appText(context, 'Commandes', 'Orders'),
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long_rounded,
      ),
      BubbleNavItem(
        label: appText(context, 'Boutique', 'Shop'),
        icon: Icons.shopping_bag_outlined,
        selectedIcon: Icons.shopping_bag_rounded,
      ),
      BubbleNavItem(
        label: appText(context, 'Profil', 'Profile'),
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
      ),
    ];
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: BubbleNavBar(
                items: items,
                selectedIndex: _indexFor(location),
                onSelected: (i) => context.go(_tabs[i]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
