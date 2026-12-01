import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../orders/presentation/utils/payment_status_ui.dart';
import '../../domain/entities/admin_payment.dart';
import '../providers/admin_providers.dart';
import 'admin_common.dart';

class AdminPaymentsPage extends ConsumerWidget {
  const AdminPaymentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(appText(context, 'Paiements', 'Payments'))),
    body: AsyncValueView(
      value: ref.watch(adminPaymentsProvider),
      data: (payments) => payments.isEmpty
          ? EmptyState(
              icon: Icons.payments_outlined,
              title: appText(context, 'Aucun paiement', 'No payments yet'),
              message: appText(
                context,
                'Les paiements apparaîtront ici avec les commandes.',
                'Payments are listed here alongside their orders.',
              ),
            )
          : RefreshIndicator(
              onRefresh: () => ref.refresh(adminPaymentsProvider.future),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: payments.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _PaymentCard(payment: payments[index]),
              ),
            ),
    ),
  );
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.payment});
  final AdminPayment payment;

  @override
  Widget build(BuildContext context) {
    final orderId = shortId(payment.orderId);
    return HekiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${appText(context, 'Commande', 'Order')} $orderId',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              PaymentStatusBadge(status: payment.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            payment.customerName,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            payment.customerPhone,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          _AmountRow(
            label: appText(context, 'Total', 'Total'),
            amount: payment.total,
          ),
          _AmountRow(
            label: appText(context, 'Déjà payé', 'Paid so far'),
            amount: payment.paidAmount,
          ),
          _AmountRow(
            label: appText(context, 'Reste à payer', 'Balance due'),
            amount: payment.balanceDue,
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.amount});
  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(formatFcfa(amount), style: Theme.of(context).textTheme.titleSmall),
      ],
    ),
  );
}
