import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/clothing_item.dart';
import '../../../catalog/presentation/widgets/service_icons.dart';

/// Ligne article : icône, nom, prix et sélecteur de quantité.
class ItemQuantityTile extends StatelessWidget {
  const ItemQuantityTile({
    super.key,
    required this.item,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final ClothingItem item;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HekiCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 20,
      borderColor: quantity > 0 ? AppColors.gold : null,
      child: Row(
        children: [
          IconBadge(icon: iconForKey(item.iconKey), size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedCatalogLabel(context, item.name),
                  style: text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(formatFcfa(item.price), style: text.bodySmall),
              ],
            ),
          ),
          if (quantity == 0)
            HekiButton(
              label: appText(context, 'Ajouter', 'Add'),
              onPressed: onAdd,
              variant: HekiButtonVariant.outline,
              expanded: false,
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepButton(icon: Icons.remove, onTap: onRemove),
                SizedBox(
                  width: 32,
                  child: Text(
                    '$quantity',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
                _StepButton(icon: Icons.add, onTap: onAdd, filled: true),
              ],
            ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: filled ? AppColors.gold : Colors.transparent,
      shape: CircleBorder(side: BorderSide.none),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            icon,
            size: 18,
            color: filled ? AppColors.ink : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
