import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/whatsapp_support.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/orders_providers.dart';
import '../../domain/entities/laundry_order.dart';
import '../utils/order_status_ui.dart';
import '../utils/payment_status_ui.dart';
import '../widgets/order_status_timeline.dart';
import '../services/invoice_pdf_service.dart';

import 'package:printing/printing.dart';

class OrderTrackingPage extends ConsumerWidget {
  const OrderTrackingPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final orderAsync = ref.watch(orderByIdProvider(orderId));
    final user = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${appText(context, 'Commande', 'Order')} ${orderId.substring(0, orderId.length > 8 ? 8 : orderId.length)}',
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
                'Cette commande n\'existe pas ou plus.',
                'This order no longer exists.',
              ),
            );
          }
          return ListView(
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
                      icon: order.status.icon,
                      size: 54,
                      highlighted: true,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.status.labelFor(context),
                            style: text.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order.status.descriptionFor(context),
                            style: text.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                appText(context, 'Étapes de votre commande', 'Order progress'),
                style: text.headlineSmall,
              ),
              const SizedBox(height: 16),
              OrderStatusTimeline(current: order.status),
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
                      text: order.address.details,
                    ),
                    _Detail(
                      icon: Icons.local_shipping_outlined,
                      text:
                          '${appText(context, 'Ramassage', 'Pickup')} : ${formatLongDate(order.pickupDate, languageCode: Localizations.localeOf(context).languageCode)} · ${order.pickupSlot}',
                    ),
                    _Detail(
                      icon: Icons.delivery_dining_outlined,
                      text:
                          '${appText(context, 'Livraison', 'Delivery')} : ${formatLongDate(order.deliveryDate, languageCode: Localizations.localeOf(context).languageCode)} · ${order.deliverySlot}',
                    ),
                    _Detail(
                      icon: Icons.checkroom_outlined,
                      text:
                          '${order.itemCount} ${appText(context, order.itemCount > 1 ? 'articles' : 'article', order.itemCount > 1 ? 'items' : 'item')}',
                    ),
                    _Detail(
                      icon: Icons.payments_outlined,
                      text:
                          '${appText(context, 'Paiement', 'Payment')} : ${localizedPaymentMethod(context, order.paymentLabel)}',
                    ),
                    _Detail(
                      icon: Icons.receipt_long_outlined,
                      text:
                          '${appText(context, 'État du paiement', 'Payment status')} : ${paymentStatusLabel(order.paymentStatus, context)}',
                    ),
                    _Detail(
                      icon: Icons.account_balance_wallet_outlined,
                      text:
                          '${appText(context, 'Payé', 'Paid')} : ${formatFcfa(order.paidAmount)} · ${appText(context, 'Reste dû', 'Balance due')} : ${formatFcfa(order.remainingBalance)}',
                    ),
                    const Divider(height: 28),
                    SummaryRow(
                      label: appText(context, 'Sous-total', 'Subtotal'),
                      value: order.subtotal,
                    ),
                    SummaryRow(
                      label: appText(
                        context,
                        'Logistique (ramassage et livraison)',
                        'Pickup and delivery',
                      ),
                      value: order.logisticsFee,
                    ),
                    const SizedBox(height: 6),
                    SummaryRow(
                      label: appText(context, 'Total', 'Total'),
                      value: order.total,
                      emphasize: true,
                    ),
                    if (order.isDelivered && order.paymentStatus == 'PAID') ...[
                      const SizedBox(height: 14),
                      _InvoiceDownloadButton(
                        order: order,
                        customerName: order.customerName ?? user?.name ?? '',
                        customerPhone: order.customerPhone ?? user?.phone ?? '',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (order.remainingBalance > 0)
                _ClientPaymentButton(order: order),
              if (order.remainingBalance > 0) const SizedBox(height: 12),
              HekiButton(
                label: appText(
                  context,
                  'Contacter le support',
                  'Contact support',
                ),
                icon: Icons.support_agent_outlined,
                variant: HekiButtonVariant.outline,
                onPressed: () => openSupportWhatsApp(context),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Bouton « Effectuer un paiement » du détail de commande côté client.
///
/// Le client règle lui-même le solde restant par mobile money ; l'administration
/// est prévenue par une notification.
class _ClientPaymentButton extends ConsumerStatefulWidget {
  const _ClientPaymentButton({required this.order});

  final LaundryOrder order;

  @override
  ConsumerState<_ClientPaymentButton> createState() =>
      _ClientPaymentButtonState();
}

class _ClientPaymentButtonState extends ConsumerState<_ClientPaymentButton> {
  bool _sending = false;

  Future<void> _openDialog() async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) =>
          _CustomerPaymentDialog(balanceDue: widget.order.remainingBalance),
    );
    if (amount == null || !mounted) return;
    setState(() => _sending = true);
    try {
      final updated = await ref.read(recordOrderPaymentProvider)(
        orderId: widget.order.id,
        amount: amount,
      );
      ref.invalidate(ordersProvider);
      ref.invalidate(orderByIdProvider(widget.order.id));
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
              'Votre paiement de ${formatFcfa(amount)} a bien été enregistré.\n'
                  'Reste à payer : ${formatFcfa(updated.remainingBalance)}.',
              'Your payment of ${formatFcfa(amount)} has been recorded.\n'
                  'Balance due: ${formatFcfa(updated.remainingBalance)}.',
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
      await _showError(error.message);
    } catch (_) {
      if (!mounted) return;
      await _showError(
        appText(
          context,
          'Le paiement n’a pas pu être enregistré. Réessayez.',
          'The payment could not be recorded. Please try again.',
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _showError(String message) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(appText(context, 'Paiement impossible', 'Payment failed')),
      content: Text(message),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => HekiButton(
    label: appText(context, 'Effectuer un paiement', 'Make a payment'),
    icon: Icons.account_balance_wallet_outlined,
    loading: _sending,
    onPressed: _sending ? null : _openDialog,
  );
}

class _CustomerPaymentDialog extends StatefulWidget {
  const _CustomerPaymentDialog({required this.balanceDue});

  final int balanceDue;

  @override
  State<_CustomerPaymentDialog> createState() => _CustomerPaymentDialogState();
}

class _CustomerPaymentDialogState extends State<_CustomerPaymentDialog> {
  late final TextEditingController _amountController = TextEditingController(
    text: widget.balanceDue.toString(),
  );
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0 || amount > widget.balanceDue) {
      setState(() {
        _error = amount == null || amount <= 0
            ? appText(
                context,
                'Saisissez un montant valide.',
                'Enter a valid amount.',
              )
            : appText(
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
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(appText(context, 'Effectuer un paiement', 'Make a payment')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${appText(context, 'Reste dû', 'Balance due')} : '
            '${formatFcfa(widget.balanceDue)}',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: TextInputType.number,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: appText(
                context,
                'Montant à payer (FCFA)',
                'Amount to pay (FCFA)',
              ),
              errorText: _error,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.phone_android_outlined,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  appText(
                    context,
                    'Paiement par Mobile Money',
                    'Payment by mobile money',
                  ),
                  style: text.bodyMedium,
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

class _InvoiceDownloadButton extends StatelessWidget {
  const _InvoiceDownloadButton({
    required this.order,
    required this.customerName,
    required this.customerPhone,
  });

  final LaundryOrder order;
  final String customerName;
  final String customerPhone;

  @override
  Widget build(BuildContext context) => HekiButton(
    label: appText(context, 'Voir la facture', 'View invoice'),
    icon: Icons.receipt_long_outlined,
    variant: HekiButtonVariant.outline,
    onPressed: () {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _InvoicePreviewPage(
            order: order,
            customerName: customerName,
            customerPhone: customerPhone,
          ),
        ),
      );
    },
  );
}

/// Facture en lecture seule : l'utilisateur peut d'abord la parcourir, puis
/// la télécharger ou revenir en arrière sans rien enregistrer.
class _InvoicePreviewPage extends StatefulWidget {
  const _InvoicePreviewPage({
    required this.order,
    required this.customerName,
    required this.customerPhone,
  });

  final LaundryOrder order;
  final String customerName;
  final String customerPhone;

  @override
  State<_InvoicePreviewPage> createState() => _InvoicePreviewPageState();
}

class _InvoicePreviewPageState extends State<_InvoicePreviewPage> {
  Future<Uint8List>? _bytes;
  bool _downloading = false;

  Future<Uint8List> _buildPdf() {
    final english = Localizations.localeOf(context).languageCode == 'en';
    return _bytes ??= const InvoicePdfService().build(
      order: widget.order,
      customerName: widget.customerName,
      customerPhone: widget.customerPhone,
      english: english,
    );
  }

  Future<void> _download() async {
    setState(() => _downloading = true);
    try {
      final bytes = await _buildPdf();
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'heki-clean-facture-${widget.order.id}.pdf',
      );
    } catch (_) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            appText(context, 'Téléchargement impossible', 'Download failed'),
          ),
          content: Text(
            appText(
              context,
              'La facture n’a pas pu être préparée. Réessayez.',
              'The invoice could not be prepared. Please try again.',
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
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fileName = 'heki-clean-facture-${widget.order.id}.pdf';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText(context, 'Aperçu de la facture', 'Invoice preview'),
        ),
      ),
      body: PdfPreview(
        build: (_) => _buildPdf(),
        useActions: false,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        allowPrinting: false,
        allowSharing: false,
        pdfFileName: fileName,
        loadingWidget: const Center(child: CircularProgressIndicator()),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: HekiButton(
            label: appText(
              context,
              'Télécharger la facture',
              'Download invoice',
            ),
            icon: Icons.download_outlined,
            loading: _downloading,
            onPressed: _downloading ? null : _download,
          ),
        ),
      ),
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
