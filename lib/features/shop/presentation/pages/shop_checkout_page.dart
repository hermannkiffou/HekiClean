import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../checkout/presentation/providers/checkout_providers.dart';
import '../providers/shop_providers.dart';

/// Validation d'une commande boutique : adresse, moyen de paiement, envoi.
class ShopCheckoutPage extends ConsumerStatefulWidget {
  const ShopCheckoutPage({super.key});

  @override
  ConsumerState<ShopCheckoutPage> createState() => _ShopCheckoutPageState();
}

class _ShopCheckoutPageState extends ConsumerState<ShopCheckoutPage> {
  final _labelController = TextEditingController();
  final _detailsController = TextEditingController();
  String? _addressId;
  bool _useNewAddress = false;
  String _method = 'MOBILE_MONEY';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(addressesProvider.future)
          .then((addresses) {
            if (!mounted || _addressId != null || addresses.isEmpty) return;
            final defaultAddress = addresses.firstWhere(
              (address) => address.isDefault,
              orElse: () => addresses.first,
            );
            setState(() => _addressId = defaultAddress.id);
          })
          .catchError((_) {});
    });
  }

  @override
  void dispose() {
    _labelController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cart = ref.read(shopCartProvider);
    if (cart.isEmpty) {
      await showAppErrorDialog(
        context,
        message: appText(
          context,
          'Votre panier boutique est vide.',
          'Your shop cart is empty.',
        ),
      );
      return;
    }

    String label;
    String details;
    if (_useNewAddress || _addressId == null) {
      label = _labelController.text.trim();
      details = _detailsController.text.trim();
      if (label.isEmpty || details.isEmpty) {
        await showAppErrorDialog(
          context,
          message: appText(
            context,
            'Renseignez le nom et l’adresse de livraison.',
            'Enter a delivery label and address.',
          ),
        );
        return;
      }
    } else {
      final addresses = ref.read(addressesProvider).valueOrNull ?? const [];
      final selected = addresses.where((a) => a.id == _addressId).toList();
      if (selected.isEmpty) {
        await showAppErrorDialog(
          context,
          message: appText(
            context,
            'Choisissez une adresse de livraison.',
            'Choose a delivery address.',
          ),
        );
        return;
      }
      label = selected.first.label;
      details = selected.first.details;
    }

    setState(() => _submitting = true);
    try {
      final order = await ref
          .read(shopDataSourceProvider)
          .placeOrder(
            lines: cart.lines,
            addressLabel: label,
            addressDetails: details,
            paymentMethod: _method,
          );
      ref.read(shopCartProvider.notifier).clear();
      ref.invalidate(shopOrdersProvider);
      ref.invalidate(shopAdminOrdersProvider);
      if (!mounted) return;
      final accepted = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: AppColors.success,
            size: 42,
          ),
          title: Text(appText(context, 'Commande envoyée', 'Order submitted')),
          content: Text(
            appText(
              context,
              'Votre commande boutique a bien été enregistrée. '
                  'Elle attend maintenant l’approbation de l’administration. '
                  'Vous recevrez une notification à chaque étape.',
              'Your shop order has been recorded. It now awaits admin '
                  'approval. You will get a notification at every step.',
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                appText(context, 'Suivre ma commande', 'Track order'),
              ),
            ),
          ],
        ),
      );
      if (accepted == true && mounted) {
        context.go(AppRoutes.shopTracking(order.id));
      }
    } on AppException catch (error) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        title: appText(context, 'Commande impossible', 'Order failed'),
        message: error.message,
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        message: appText(
          context,
          'La commande n’a pas pu être envoyée. Réessayez.',
          'The order could not be submitted. Please try again.',
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(shopCartProvider);
    final fee = ref.watch(shopDeliveryFeeProvider);
    final addresses = ref.watch(addressesProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(appText(context, 'Finaliser la commande', 'Checkout')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            appText(context, 'Adresse de livraison', 'Delivery address'),
            style: text.titleMedium,
          ),
          const SizedBox(height: 10),
          AsyncValueView(
            value: addresses,
            data: (list) => Column(
              children: [
                for (final address in list) ...[
                  HekiCard(
                    padding: const EdgeInsets.all(12),
                    radius: 18,
                    onTap: () => setState(() {
                      _addressId = address.id;
                      _useNewAddress = false;
                    }),
                    color: !_useNewAddress && _addressId == address.id
                        ? (Theme.of(context).brightness == Brightness.dark
                              ? AppColors.darkSurfaceHigh
                              : AppColors.goldSoft)
                        : null,
                    child: Row(
                      children: [
                        Icon(
                          !_useNewAddress && _addressId == address.id
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(address.label, style: text.titleSmall),
                              const SizedBox(height: 2),
                              Text(address.details, style: text.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                HekiCard(
                  padding: const EdgeInsets.all(12),
                  radius: 18,
                  onTap: () => setState(() => _useNewAddress = true),
                  color: _useNewAddress
                      ? (Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkSurfaceHigh
                            : AppColors.goldSoft)
                      : null,
                  child: Row(
                    children: [
                      Icon(
                        _useNewAddress
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        appText(
                          context,
                          'Une autre adresse',
                          'Another address',
                        ),
                        style: text.titleSmall,
                      ),
                    ],
                  ),
                ),
                if (_useNewAddress || list.isEmpty) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: _labelController,
                    decoration: InputDecoration(
                      labelText: appText(
                        context,
                        'Nom du lieu (ex. Domicile)',
                        'Place name (e.g. Home)',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _detailsController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: appText(
                        context,
                        'Adresse complète',
                        'Full address',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            appText(context, 'Moyen de paiement', 'Payment method'),
            style: text.titleMedium,
          ),
          const SizedBox(height: 10),
          HekiCard(
            padding: const EdgeInsets.all(14),
            radius: 20,
            child: Column(
              children: [
                _PaymentOption(
                  icon: Icons.phone_android_outlined,
                  title: appText(context, 'Mobile Money', 'Mobile money'),
                  subtitle: appText(
                    context,
                    'Déclarez votre paiement et indiquez le solde restant.',
                    'Declare your payment and see the remaining balance.',
                  ),
                  selected: _method == 'MOBILE_MONEY',
                  onTap: () => setState(() => _method = 'MOBILE_MONEY'),
                ),
                const SizedBox(height: 10),
                _PaymentOption(
                  icon: Icons.payments_outlined,
                  title: appText(context, 'Espèces', 'Cash'),
                  subtitle: appText(
                    context,
                    'Règlement à la livraison.',
                    'Pay on delivery.',
                  ),
                  selected: _method == 'CASH',
                  onTap: () => setState(() => _method = 'CASH'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          HekiCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appText(context, 'Récapitulatif', 'Summary'),
                  style: text.titleMedium,
                ),
                const SizedBox(height: 10),
                for (final line in cart.lines)
                  SummaryRow(
                    label: '${line.product.name} × ${line.quantity}',
                    value: line.total,
                  ),
                const Divider(height: 20),
                SummaryRow(
                  label: appText(context, 'Sous-total', 'Subtotal'),
                  value: cart.subtotal,
                ),
                SummaryRow(
                  label: appText(context, 'Livraison', 'Delivery'),
                  value: cart.isEmpty ? 0 : fee,
                ),
                const SizedBox(height: 6),
                SummaryRow(
                  label: appText(context, 'Total', 'Total'),
                  value: cart.subtotal + (cart.isEmpty ? 0 : fee),
                  emphasize: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          HekiButton(
            label: appText(context, 'Confirmer la commande', 'Confirm order'),
            icon: Icons.check_circle_outline,
            loading: _submitting,
            onPressed: _submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: scheme.primary,
            ),
            const SizedBox(width: 12),
            Icon(icon, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
