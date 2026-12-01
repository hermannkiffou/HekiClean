import 'package:flutter/material.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/theme/app_colors.dart';

String paymentStatusLabel(String status, BuildContext context) => appText(
  context,
  switch (status) {
    'PAID' => 'Payé totalement',
    'PARTIALLY_PAID' => 'Payé en partie',
    _ => 'Impayé',
  },
  switch (status) {
    'PAID' => 'Fully paid',
    'PARTIALLY_PAID' => 'Partially paid',
    _ => 'Unpaid',
  },
);

Color paymentStatusColor(String status) => switch (status) {
  'PAID' => AppColors.success,
  'PARTIALLY_PAID' => AppColors.gold,
  _ => AppColors.danger,
};

class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = paymentStatusColor(status);
    final background = status == 'PARTIALLY_PAID'
        ? AppColors.gold
        : color.withValues(alpha: 0.16);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        paymentStatusLabel(status, context),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          color: status == 'PARTIALLY_PAID' ? AppColors.ink : color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
