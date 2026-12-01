import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../utils/shop_status_ui.dart';

/// Suivi d'une commande boutique : étapes, détails et paiement du solde.
class ShopOrderTrackingPage extends ConsumerWidget {
  const ShopOrderTrackingPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(shopOrderByIdProvider(orderId));
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${appText(context, 'Commande boutique', 'Shop order')} #${formatShortId(orderId)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: AsyncValueView(
        value: orderAsync,
        data: (order) {
          if (order == null) {
            return EmptyState(
              icon: Icons.search_off,
              title: appText(
                context,
                'Commande introuvable',
                'Order not found',
              ),
              message: appText(
                context,
                'Cette commande boutique n’existe pas ou plus.',
                'This shop order no longer exists.',
              ),
            );
          }
          final status = order.status;
          final english = Localizations.localeOf(context).languageCode == 'en';
          final progress = shopProgress(status);

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(shopOrdersProvider);
              await ref.read(shopOrdersProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      IconBadge(
                        icon: shopStatusIcon(status),
                        size: 54,
                        highlighted: true,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shopStatusLabel(status, english: english),
                              style: text.titleLarge?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              shopStatusDescription(status, english: english),
                              style: text.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress.step / progress.total,
                    minHeight: 8,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${appText(context, 'Étape', 'Step')} ${progress.step} / ${progress.total}',
                  style: text.labelSmall,
                ),
                const SizedBox(height: 20),
                _ShopTimeline(current: status),
                const SizedBox(height: 8),
                HekiCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appText(context, 'Détails', 'Details'),
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      _Detail(
                        icon: Icons.location_on_outlined,
                        text: '${order.addressLabel} : ${order.addressDetails}',
                      ),
                      _Detail(
                        icon: Icons.payments_outlined,
                        text:
                            '${appText(context, 'Paiement', 'Payment')} : ${_paymentLabel(order.paymentMethod, english)}',
                      ),
                      _Detail(
                        icon: Icons.account_balance_wallet_outlined,
                        text:
                            '${appText(context, 'Payé', 'Paid')} : ${formatFcfa(order.paidAmount)} · '
                            '${appText(context, 'Reste dû', 'Balance due')} : ${formatFcfa(order.remainingBalance)}',
                      ),
                      if (order.isDelivered && !order.isFullyPaid) ...[
                        const SizedBox(height: 8),
                        Text(
                          appText(
                            context,
                            'La livraison est bloquée tant que la commande n’est pas totalement payée.',
                            'Delivery is blocked until the order is fully paid.',
                          ),
                          style: text.bodySmall?.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                      const Divider(height: 24),
                      SummaryRow(
                        label: appText(context, 'Sous-total', 'Subtotal'),
                        value: order.subtotal,
                      ),
                      SummaryRow(
                        label: appText(context, 'Livraison', 'Delivery'),
                        value: order.logisticsFee,
                      ),
                      const SizedBox(height: 6),
                      SummaryRow(
                        label: appText(context, 'Total', 'Total'),
                        value: order.total,
                        emphasize: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                HekiCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appText(context, 'Articles', 'Items'),
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      for (final line in order.lines) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${line.name} × ${line.quantity}',
                                style: text.bodyMedium,
                              ),
                            ),
                            Text(
                              formatFcfa(line.total),
                              style: text.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
                if (order.canPay) ...[
                  const SizedBox(height: 20),
                  _PayButton(order: order),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

String _paymentLabel(String method, bool english) {
  if (method == 'CASH') {
    return english ? 'Cash on delivery' : 'Espèces à la livraison';
  }
  return english ? 'Mobile money' : 'Mobile Money';
}

class _ShopTimeline extends StatelessWidget {
  const _ShopTimeline({required this.current});

  final ShopOrderStatus current;

  @override
  Widget build(BuildContext context) {
    final steps = ShopOrderStatus.values
        .where((status) => status != ShopOrderStatus.cancelled)
        .toList(growable: false);
    final currentIndex = steps.indexOf(current);
    final english = Localizations.localeOf(context).languageCode == 'en';
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 34,
                child: Column(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i <= currentIndex
                            ? AppColors.gold
                            : scheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        i < currentIndex
                            ? Icons.check_rounded
                            : shopStatusIcon(steps[i]),
                        size: 17,
                        color: i <= currentIndex
                            ? AppColors.ink
                            : scheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                    if (i < steps.length - 1)
                      Container(
                        width: 2,
                        height: 34,
                        color: i < currentIndex
                            ? AppColors.gold
                            : scheme.outlineVariant,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    shopStatusLabel(steps[i], english: english),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: i == currentIndex
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: i <= currentIndex
                          ? null
                          : scheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        if (current == ShopOrderStatus.cancelled) ...[
          const SizedBox(height: 10),
          HekiCard(
            color: Theme.of(context).colorScheme.errorContainer,
            padding: const EdgeInsets.all(14),
            child: Text(
              shopStatusDescription(current, english: english),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ],
    );
  }
}

class _PayButton extends ConsumerStatefulWidget {
  const _PayButton({required this.order});

  final ShopOrder order;

  @override
  ConsumerState<_PayButton> createState() => _PayButtonState();
}

class _PayButtonState extends ConsumerState<_PayButton> {
  bool _sending = false;

  Future<void> _openDialog() async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) =>
          _ShopPaymentDialog(balanceDue: widget.order.remainingBalance),
    );
    if (amount == null || !mounted) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(shopDataSourceProvider)
          .pay(widget.order.id, amount, 'MOBILE_MONEY');
      ref.invalidate(shopOrdersProvider);
      ref.invalidate(shopOrderByIdProvider(widget.order.id));
      ref.invalidate(shopAdminOrdersProvider);
      ref.invalidate(shopAdminEventsProvider);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: AppColors.success,
            size: 42,
          ),
          title: Text(
            appText(context, 'Paiement enregistré', 'Payment recorded'),
          ),
          content: Text(
            appText(
              context,
              'Votre paiement de ${formatFcfa(amount)} a été enregistré. '
                  'Le solde affiché sera mis à jour.',
              'Your payment of ${formatFcfa(amount)} has been recorded. '
                  'The displayed balance will be updated.',
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } on AppException catch (error) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        title: appText(context, 'Paiement impossible', 'Payment failed'),
        message: error.message,
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        message: appText(
          context,
          'Le paiement n’a pas pu être enregistré. Réessayez.',
          'The payment could not be recorded. Please try again.',
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => HekiButton(
    label: appText(context, 'Effectuer un paiement', 'Make a payment'),
    icon: Icons.account_balance_wallet_outlined,
    loading: _sending,
    onPressed: _sending ? null : _openDialog,
  );
}

class _ShopPaymentDialog extends StatefulWidget {
  const _ShopPaymentDialog({required this.balanceDue});

  final int balanceDue;

  @override
  State<_ShopPaymentDialog> createState() => _ShopPaymentDialogState();
}

class _ShopPaymentDialogState extends State<_ShopPaymentDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.balanceDue.toString(),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = int.tryParse(_controller.text.trim().replaceAll(' ', ''));
    if (amount == null || amount <= 0) {
      setState(() {
        _error = appText(
          context,
          'Saisissez un montant valide.',
          'Enter a valid amount.',
        );
      });
      return;
    }
    if (amount > widget.balanceDue) {
      setState(() {
        _error = appText(
          context,
          'Le montant dépasse le solde dû.',
          'The amount exceeds the balance due.',
        );
      });
      return;
    }
    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(appText(context, 'Effectuer un paiement', 'Make a payment')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${appText(context, 'Reste dû', 'Balance due')} : '
            '${formatFcfa(widget.balanceDue)}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: appText(
                context,
                'Montant payé (FCFA)',
                'Amount paid (FCFA)',
              ),
              errorText: _error,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.phone_android_outlined, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  appText(
                    context,
                    'Paiement Mobile Money déclaré',
                    'Declared mobile money payment',
                  ),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appText(context, 'Annuler', 'Cancel')),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(appText(context, 'Payer', 'Pay')),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
