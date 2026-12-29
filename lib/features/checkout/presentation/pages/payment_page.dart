import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../../orders/domain/entities/new_order_request.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../domain/entities/payment_method.dart';
import '../providers/checkout_providers.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key});

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  String _methodId = 'om';
  bool _processing = false;

  Future<void> _pay(PaymentMethod method) async {
    final draft = ref.read(checkoutProvider);
    final cart = ref.read(cartProvider);
    final pricing = ref.read(pricingProvider);
    final address = draft.address;

    if (address == null) {
      await showAppErrorDialog(
        context,
        title: appText(context, 'Adresse manquante', 'Missing address'),
        message: appText(
          context,
          'Veuillez d\'abord choisir une adresse.',
          'Please choose an address first.',
        ),
      );
      return;
    }

    setState(() => _processing = true);
    try {
      final order = await ref.read(placeOrderProvider)(
        NewOrderRequest(
          lines: cart.lines,
          address: address,
          pickupDate: draft.pickupDate,
          pickupSlot: draft.pickupSlot,
          deliveryDate: draft.deliveryDate,
          deliverySlot: draft.deliverySlot,
          payment: method,
          logisticsFee: pricing.logisticsFee,
        ),
      );
      ref.read(cartProvider.notifier).clear();
      ref.invalidate(ordersProvider);
      if (!mounted) return;
      final router = GoRouter.of(context);
      router.go(AppRoutes.home);
      router.push(AppRoutes.tracking(order.id));
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _processing = false);
      await showAppErrorDialog(
        context,
        title: appText(context, 'Commande non validée', 'Order not placed'),
        message: e.message,
      );
      return;
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final cart = ref.watch(cartProvider);
    final pricing = ref.watch(pricingProvider);
    final draft = ref.watch(checkoutProvider);
    final methods = ref.watch(paymentMethodsProvider);

    final list = methods.value ?? const <PaymentMethod>[];
    PaymentMethod? selected;
    for (final m in list) {
      if (m.id == _methodId) selected = m;
    }
    selected ??= list.isEmpty ? null : list.first;

    return Scaffold(
      appBar: AppBar(title: Text(appText(context, 'Paiement', 'Payment'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          HekiCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appText(context, 'Récapitulatif', 'Summary'),
                  style: text.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final line in cart.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${line.quantity} × ${localizedCatalogLabel(context, line.item.name)}',
                            style: text.bodyMedium,
                          ),
                        ),
                        Text(formatFcfa(line.total), style: text.bodyMedium),
                      ],
                    ),
                  ),
                const Divider(height: 28),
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
                  label: appText(context, 'Total à payer', 'Total due'),
                  value: pricing.total,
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
                  appText(
                    context,
                    'Ramassage & livraison',
                    'Pickup & delivery',
                  ),
                  style: text.titleMedium,
                ),
                const SizedBox(height: 12),
                _InfoLine(
                  icon: Icons.location_on_outlined,
                  text:
                      draft.address?.details ??
                      appText(
                        context,
                        'Aucune adresse choisie.',
                        'No address selected.',
                      ),
                ),
                _InfoLine(
                  icon: Icons.local_shipping_outlined,
                  text:
                      '${appText(context, 'Ramassage', 'Pickup')} : ${formatLongDate(draft.pickupDate, languageCode: Localizations.localeOf(context).languageCode)} · ${draft.pickupSlot}',
                ),
                _InfoLine(
                  icon: Icons.delivery_dining_outlined,
                  text:
                      '${appText(context, 'Livraison', 'Delivery')} : ${formatLongDate(draft.deliveryDate, languageCode: Localizations.localeOf(context).languageCode)} · ${draft.deliverySlot}',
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
                  appText(context, 'Moyen de paiement', 'Payment method'),
                  style: text.titleMedium,
                ),
                const SizedBox(height: 12),
                AsyncValueView(
                  value: methods,
                  data: (items) => Column(
                    children: [
                      for (final method in items) ...[
                        HekiCard(
                          radius: 18,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          color: scheme.surfaceContainerHighest,
                          borderColor: method.id == selected?.id
                              ? AppColors.gold
                              : Colors.transparent,
                          onTap: () => setState(() => _methodId = method.id),
                          child: Row(
                            children: [
                              Icon(
                                method.kind == PaymentKind.cash
                                    ? Icons.payments_outlined
                                    : Icons.smartphone_outlined,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  localizedPaymentMethod(context, method.label),
                                  style: text.titleSmall,
                                ),
                              ),
                              Icon(
                                method.id == selected?.id
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: method.id == selected?.id
                                    ? AppColors.gold
                                    : scheme.outline,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
                if (selected?.kind == PaymentKind.cash)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 19,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            appText(
                              context,
                              'Vous réglez ${formatFcfa(pricing.total)}, logistique incluse, en espèces au coursier ${selected?.id == 'cash-pickup' ? 'lors du ramassage' : 'lors de la livraison'}.',
                              'Pay ${formatFcfa(pricing.total)}, including pickup and delivery, in cash to the courier ${selected?.id == 'cash-pickup' ? 'at pickup' : 'on delivery'}.',
                            ),
                            style: text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: HekiButton(
            label: selected?.kind == PaymentKind.cash
                ? '${appText(context, 'Confirmer', 'Confirm')} · ${formatFcfa(pricing.total)}'
                : '${appText(context, 'Payer', 'Pay')} ${formatFcfa(pricing.total)}',
            variant: HekiButtonVariant.blue,
            loading: _processing,
            onPressed: selected == null ? null : () => _pay(selected!),
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
