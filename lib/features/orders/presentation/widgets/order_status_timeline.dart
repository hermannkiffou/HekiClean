import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/order_status.dart';
import '../utils/order_status_ui.dart';

/// Timeline verticale : ramassage → traitement → livraison.
class OrderStatusTimeline extends StatelessWidget {
  const OrderStatusTimeline({super.key, required this.current});

  final OrderStatus current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final steps = OrderStatus.values;
    final currentIndex = steps.indexOf(current);

    return Column(
      children: List.generate(steps.length, (i) {
        final step = steps[i];
        final isDone = i < currentIndex;
        final isCurrent = i == currentIndex;
        final isLast = i == steps.length - 1;

        final Color fill = isCurrent
            ? AppColors.gold
            : (isDone ? scheme.primary : Colors.transparent);
        final Color border = isCurrent
            ? AppColors.gold
            : (isDone ? scheme.primary : scheme.outline);
        final Color iconColor = isCurrent
            ? AppColors.ink
            : (isDone
                  ? scheme.onPrimary
                  : scheme.onSurface.withValues(alpha: 0.45));

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fill,
                      border: Border.all(color: border, width: 2),
                    ),
                    child: Icon(
                      isDone ? Icons.check : step.icon,
                      size: 18,
                      color: iconColor,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: isDone ? scheme.primary : scheme.outline,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 7, bottom: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.labelFor(context),
                        style: text.titleSmall?.copyWith(
                          color: isDone || isCurrent
                              ? scheme.onSurface
                              : scheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(height: 3),
                        Text(
                          step.descriptionFor(context),
                          style: text.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
