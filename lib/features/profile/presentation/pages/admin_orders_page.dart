import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../../orders/domain/entities/laundry_order.dart';
import '../../../orders/domain/entities/order_status.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../orders/presentation/utils/order_status_ui.dart';
import '../../../orders/presentation/utils/payment_status_ui.dart';
import '../providers/admin_providers.dart';
import 'admin_common.dart';

/// Commandes administrateur, filtrées par étape du parcours :
/// ramassage prévu → collecte → traitement → prêt → livraison → livré.
class AdminOrdersPage extends ConsumerWidget {
  const AdminOrdersPage({super.key, this.initialStatus, this.focusOrderId});

  final OrderStatus? initialStatus;

  /// Commande à déplier automatiquement (notification de nouvelle commande).
  final String? focusOrderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // « Toutes » reste en dernier pour laisser la priorité aux commandes
    // encore en cours ; l'onglet « Toutes » n'est plus l'onglet par défaut.
    final statuses = <OrderStatus?>[...OrderStatus.values, null];
    final index = initialStatus == null ? 0 : statuses.indexOf(initialStatus);
    final orders = ref.watch(adminOrdersProvider);

    int countFor(OrderStatus? status) =>
        orders.valueOrNull
            ?.where((order) => status == null || order.status == status)
            .length ??
        0;

    return DefaultTabController(
      length: statuses.length,
      initialIndex: index < 0 ? 0 : index,
      child: Scaffold(
        appBar: AppBar(
          title: Text(appText(context, 'Commandes', 'Orders')),
          actions: [
            const NotificationBell(),
            IconButton(
              tooltip: appText(context, 'Actualiser', 'Refresh'),
              onPressed: () => ref.invalidate(adminOrdersProvider),
              icon: const Icon(Icons.refresh),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              for (final status in statuses)
                Tab(
                  text:
                      '${status == null ? appText(context, 'Toutes', 'All') : status.labelFor(context)} (${countFor(status)})',
                ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final status in statuses)
              AdminOrdersView(status: status, focusOrderId: focusOrderId),
          ],
        ),
      ),
    );
  }
}

class AdminOrdersView extends ConsumerWidget {
  const AdminOrdersView({super.key, this.status, this.focusOrderId});

  final OrderStatus? status;
  final String? focusOrderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(adminOrdersProvider),
    data: (all) {
      final list = status == null
          ? all
          : all
                .where((order) => order.status == status)
                .toList(growable: false);
      if (list.isEmpty) {
        return EmptyState(
          icon: status?.icon ?? Icons.receipt_long_outlined,
          title: appText(context, 'Aucune commande', 'No orders yet'),
          message: status == null
              ? appText(
                  context,
                  'Les commandes des clients apparaîtront ici.',
                  'Customer orders will appear here.',
                )
              : appText(
                  context,
                  'Aucune commande à l’étape « ${status!.labelFor(context)} ».',
                  'No orders at the “${status!.labelFor(context)}” stage.',
                ),
        );
      }
      return RefreshIndicator(
        onRefresh: () => ref.refresh(adminOrdersProvider.future),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _AdminOrderCard(
            key: ValueKey('admin-order-${list[index].id}'),
            order: list[index],
            initiallyExpanded: list[index].id == focusOrderId,
          ),
        ),
      );
    },
  );
}

class _AdminOrderCard extends ConsumerStatefulWidget {
  const _AdminOrderCard({
    super.key,
    required this.order,
    this.initiallyExpanded = false,
  });

  final LaundryOrder order;
  final bool initiallyExpanded;

  @override
  ConsumerState<_AdminOrderCard> createState() => _AdminOrderCardState();
}

class _AdminOrderCardState extends ConsumerState<_AdminOrderCard> {
  bool _updating = false;
  bool _recordingPayment = false;
  bool _assigningLaundry = false;
  late bool _expanded = widget.initiallyExpanded;

  @override
  void initState() {
    super.initState();
    if (widget.initiallyExpanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.ensureVisible(
          context,
          alignment: 0.08,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final next = _nextStatus(order.status);
    final laundries = ref.watch(adminLaundriesProvider);
    final orderId = shortId(order.id);

    return HekiCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Résumé toujours visible : le détail se déroule juste en dessous.
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${appText(context, 'Commande', 'Order')} $orderId',
                          style: text.titleSmall,
                        ),
                      ),
                      Text(formatFcfa(order.total), style: text.titleSmall),
                      const SizedBox(width: 2),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 220),
                        child: Icon(Icons.expand_more, color: scheme.outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(order.status.icon, size: 16, color: scheme.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          order.status.labelFor(context),
                          style: text.bodyMedium,
                        ),
                      ),
                      PaymentStatusBadge(status: order.paymentStatus),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      if (order.customerName != null) order.customerName!,
                      if (order.customerPhone != null &&
                          order.customerPhone!.isNotEmpty)
                        order.customerPhone!,
                    ].join(' · '),
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${appText(context, 'Reste dû', 'Balance due')} : '
                    '${formatFcfa(order.remainingBalance)} · '
                    '${order.itemCount} ${appText(context, order.itemCount > 1 ? 'articles' : 'article', order.itemCount > 1 ? 'items' : 'item')}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => _openPayments(context),
                icon: const Icon(Icons.payments_outlined, size: 18),
                label: Text(appText(context, 'Paiements', 'Payments')),
              ),
              TextButton.icon(
                onPressed: () => _openHistory(context),
                icon: const Icon(Icons.history, size: 18),
                label: Text(appText(context, 'Historique', 'History')),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 18),
                        Text(order.address.details, style: text.bodySmall),
                        const SizedBox(height: 6),
                        Text(
                          order.lines
                              .map(
                                (line) =>
                                    '${line.quantity} × ${localizedCatalogLabel(context, line.item.name)}',
                              )
                              .join(' · '),
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: 10),
                        if (_assigningLaundry)
                          const SizedBox(
                            height: 54,
                            child: Center(child: HekiLoader(size: 28)),
                          )
                        else
                          laundries.when(
                            data: (list) {
                              final currentId = order.laundryId;
                              // Une commande peut référencer une blanchisserie
                              // supprimée ou pas encore chargée : sans entrée
                              // correspondante, le menu déroulant lève une
                              // assertion et casse tout l'écran.
                              final hasCurrent =
                                  currentId != null &&
                                  list.any(
                                    (laundry) => laundry.id == currentId,
                                  );
                              final itemIds = [
                                '',
                                ...list.map((laundry) => laundry.id),
                                if (currentId != null && !hasCurrent) currentId,
                              ];
                              return DropdownButtonFormField<String>(
                                key: ValueKey(
                                  'laundry-${order.id}-${itemIds.join('|')}',
                                ),
                                initialValue: currentId ?? '',
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: appText(
                                    context,
                                    'Blanchisserie assignée',
                                    'Assigned laundry partner',
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.local_laundry_service_outlined,
                                  ),
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: '',
                                    child: Text(
                                      appText(
                                        context,
                                        'Aucune blanchisserie',
                                        'No laundry partner',
                                      ),
                                    ),
                                  ),
                                  for (final laundry in list)
                                    DropdownMenuItem(
                                      value: laundry.id,
                                      enabled:
                                          laundry.active ||
                                          laundry.id == currentId,
                                      child: Text(
                                        '${laundry.name}${laundry.active ? '' : ' · ${appText(context, 'désactivée', 'inactive')}'}',
                                      ),
                                    ),
                                  if (currentId != null && !hasCurrent)
                                    DropdownMenuItem(
                                      value: currentId,
                                      child: Text(
                                        appText(
                                          context,
                                          'Blanchisserie actuelle',
                                          'Current laundry partner',
                                        ),
                                      ),
                                    ),
                                ],
                                onChanged: _updating
                                    ? null
                                    : (value) {
                                        if (value == null ||
                                            value == order.laundryId) {
                                          return;
                                        }
                                        _assignLaundry(
                                          context,
                                          value.isEmpty ? null : value,
                                        );
                                      },
                              );
                            },
                            loading: () => const SizedBox(height: 48),
                            error: (error, _) =>
                                Text(error.toString(), style: text.bodySmall),
                          ),
                        const SizedBox(height: 10),
                        if (order.remainingBalance > 0) ...[
                          if (_recordingPayment)
                            const SizedBox(
                              height: 44,
                              child: Center(child: HekiLoader(size: 28)),
                            )
                          else
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _updating
                                    ? null
                                    : () => _showRecordPayment(
                                        context,
                                        orderId: order.id,
                                        balanceDue: order.remainingBalance,
                                      ),
                                icon: const Icon(Icons.add_card),
                                label: Text(
                                  appText(
                                    context,
                                    'Payer cette commande',
                                    'Record payment',
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),
                        ],
                        if (next == null)
                          Text(
                            appText(
                              context,
                              'Commande terminée',
                              'Order completed',
                            ),
                          )
                        else if (next == OrderStatus.livre &&
                            order.remainingBalance > 0)
                          Text(
                            appText(
                              context,
                              'Livraison bloquée : le solde doit être intégralement réglé.',
                              'Delivery is blocked until the balance is fully paid.',
                            ),
                            style: text.bodySmall?.copyWith(
                              color: AppColors.danger,
                            ),
                          )
                        else if (_updating)
                          const SizedBox(
                            height: 48,
                            child: Center(child: HekiLoader(size: 28)),
                          )
                        else
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _advance(context, next),
                              icon: const Icon(Icons.arrow_forward),
                              label: Text(
                                '${appText(context, 'Passer à l’étape', 'Move to')} « ${next.labelFor(context)} »',
                              ),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Future<void> _advance(BuildContext context, OrderStatus next) async {
    setState(() => _updating = true);
    try {
      await ref.read(updateOrderStatusProvider)(widget.order.id, next);
      if (context.mounted) {
        await showAdminMessage(
          context,
          appText(context, 'Étape mise à jour', 'Order updated'),
          '${appText(context, 'La commande est maintenant à l’étape', 'The order is now')} « ${next.labelFor(context)} ».',
          icon: Icons.check_circle_outline,
          color: AppColors.success,
        );
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (mounted && context.mounted) _refreshOrderLists();
      }
    } on AppException catch (error) {
      if (context.mounted) {
        await showAdminMessage(
          context,
          appText(context, 'Échec de la mise à jour', 'Update failed'),
          error.message,
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  void _refreshOrderLists() {
    ref.invalidate(adminOrdersProvider);
    ref.invalidate(ordersProvider);
    ref.invalidate(adminPaymentsProvider);
    ref.invalidate(orderByIdProvider(widget.order.id));
  }

  Future<void> _assignLaundry(BuildContext context, String? laundryId) async {
    setState(() => _assigningLaundry = true);
    try {
      await ref.read(assignOrderToLaundryProvider)(
        orderId: widget.order.id,
        laundryId: laundryId,
      );
      if (!context.mounted) return;
      await showAdminMessage(
        context,
        appText(context, 'Blanchisserie assignée', 'Laundry partner assigned'),
        appText(
          context,
          'L’affectation de la commande a été enregistrée.',
          'The order assignment has been saved.',
        ),
        icon: Icons.check_circle_outline,
        color: AppColors.success,
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (mounted && context.mounted) ref.invalidate(adminOrdersProvider);
    } on AppException catch (error) {
      if (context.mounted) {
        await showAdminMessage(
          context,
          appText(context, 'Affectation impossible', 'Assignment failed'),
          error.message,
        );
      }
    } finally {
      if (mounted) setState(() => _assigningLaundry = false);
    }
  }

  Future<void> _showRecordPayment(
    BuildContext context, {
    required String orderId,
    required int balanceDue,
  }) async {
    final input = await showDialog<AdminPaymentInput>(
      context: context,
      builder: (_) => RecordAdminPaymentDialog(balanceDue: balanceDue),
    );
    if (input == null || !context.mounted) return;
    // Let the form route finish closing before starting updates that rebuild tabs.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted || !context.mounted) return;
    setState(() => _recordingPayment = true);
    try {
      await ref.read(recordAdminPaymentProvider)(
        orderId: orderId,
        amount: input.amount,
        method: input.method,
      );
      if (!context.mounted) return;
      await showAdminMessage(
        context,
        appText(context, 'Paiement enregistré', 'Payment recorded'),
        appText(
          context,
          'Le paiement a été rattaché à cette commande.',
          'The payment is linked to this order.',
        ),
        icon: Icons.check_circle_outline,
        color: AppColors.success,
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (mounted && context.mounted) _refreshOrderLists();
    } on AppException catch (error) {
      if (context.mounted) {
        await showAdminMessage(
          context,
          appText(context, 'Paiement non enregistré', 'Payment failed'),
          error.message,
        );
      }
    } finally {
      if (mounted) setState(() => _recordingPayment = false);
    }
  }

  Future<void> _openPayments(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _OrderPaymentsSheet(order: widget.order),
      );

  Future<void> _openHistory(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _OrderHistorySheet(order: widget.order),
  );

  OrderStatus? _nextStatus(OrderStatus status) => switch (status) {
    OrderStatus.ramassagePrevu => OrderStatus.collecte,
    OrderStatus.collecte => OrderStatus.enTraitement,
    OrderStatus.enTraitement => OrderStatus.pret,
    OrderStatus.pret => OrderStatus.enLivraison,
    OrderStatus.enLivraison => OrderStatus.livre,
    OrderStatus.livre => null,
  };
}

String _paymentMethodLabel(BuildContext context, String method) => appText(
  context,
  method == 'CASH' ? 'Espèces' : 'Mobile Money',
  method == 'CASH' ? 'Cash' : 'Mobile money',
);

String _paymentStateLabel(BuildContext context, String status) => appText(
  context,
  switch (status) {
    'SUCCEEDED' => 'Réussi',
    'PENDING' => 'En attente',
    'FAILED' => 'Échoué',
    'REFUNDED' => 'Remboursé',
    _ => status,
  },
  switch (status) {
    'SUCCEEDED' => 'Succeeded',
    'PENDING' => 'Pending',
    'FAILED' => 'Failed',
    'REFUNDED' => 'Refunded',
    _ => status,
  },
);

class _PaymentStateChip extends StatelessWidget {
  const _PaymentStateChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'SUCCEEDED' => AppColors.success,
      'PENDING' => AppColors.gold,
      'FAILED' => AppColors.danger,
      _ => Theme.of(context).colorScheme.outline,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        _paymentStateLabel(context, status),
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Feuille des paiements individuels rattachés à une commande.
class _OrderPaymentsSheet extends ConsumerWidget {
  const _OrderPaymentsSheet({required this.order});

  final LaundryOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final payments = ref.watch(orderPaymentsProvider(order.id));
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.62,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appText(context, 'Paiements de la commande', 'Order payments'),
              style: text.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${appText(context, 'Commande', 'Order')} ${shortId(order.id)} · '
              '${appText(context, 'Payé', 'Paid')} ${formatFcfa(order.paidAmount)} / ${formatFcfa(order.total)}',
              style: text.bodySmall,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: AsyncValueView(
                value: payments,
                data: (items) {
                  if (items.isEmpty) {
                    return EmptyState(
                      icon: Icons.payments_outlined,
                      title: appText(context, 'Aucun paiement', 'No payments'),
                      message: appText(
                        context,
                        'Aucun encaissement n’a encore été enregistré pour cette commande.',
                        'No payment has been recorded for this order yet.',
                      ),
                    );
                  }
                  final sorted = [...items]
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: sorted.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final payment = sorted[index];
                      return HekiCard(
                        padding: const EdgeInsets.all(14),
                        radius: 18,
                        child: Row(
                          children: [
                            IconBadge(
                              icon: payment.method == 'CASH'
                                  ? Icons.payments_outlined
                                  : Icons.phone_android_outlined,
                              size: 40,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    formatFcfa(payment.amount),
                                    style: text.titleSmall,
                                  ),
                                  Text(
                                    '${_paymentMethodLabel(context, payment.method)} · '
                                    '${formatShortDate(payment.createdAt, languageCode: locale)} '
                                    '${formatTime(payment.createdAt)}',
                                    style: text.bodySmall,
                                  ),
                                  if (payment.providerReference != null &&
                                      payment.providerReference!.isNotEmpty)
                                    Text(
                                      payment.providerReference!,
                                      style: text.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _PaymentStateChip(status: payment.status),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Feuille de l'historique : chaque étape et paiement avec date et heure.
class _OrderHistorySheet extends ConsumerWidget {
  const _OrderHistorySheet({required this.order});

  final LaundryOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final history = ref.watch(orderHistoryProvider(order.id));
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.62,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              appText(context, 'Historique de la commande', 'Order history'),
              style: text.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${appText(context, 'Commande', 'Order')} ${shortId(order.id)} · '
              '${order.status.labelFor(context)}',
              style: text.bodySmall,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: AsyncValueView(
                value: history,
                data: (items) {
                  if (items.isEmpty) {
                    return EmptyState(
                      icon: Icons.history,
                      title: appText(
                        context,
                        'Aucun historique',
                        'No history yet',
                      ),
                      message: appText(
                        context,
                        'Les étapes de la commande apparaîtront ici.',
                        'Order stages will appear here.',
                      ),
                    );
                  }
                  final sorted = [...items]
                    ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: sorted.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final entry = sorted[index];
                      final color = entry.payment
                          ? AppColors.gold
                          : scheme.primary;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              entry.payment
                                  ? Icons.payments_outlined
                                  : entry.newStatus.icon,
                              size: 18,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.payment
                                      ? appText(
                                          context,
                                          'Paiement enregistré',
                                          'Payment recorded',
                                        )
                                      : entry.newStatus.labelFor(context),
                                  style: text.titleSmall,
                                ),
                                Text(
                                  '${formatShortDate(entry.occurredAt, languageCode: locale)} '
                                  '${formatTime(entry.occurredAt)}',
                                  style: text.bodySmall,
                                ),
                                if (entry.note != null &&
                                    entry.note!.isNotEmpty)
                                  Text(entry.note!, style: text.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
