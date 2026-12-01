import 'package:flutter/material.dart';

import '../../../../core/localization/app_text.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../catalog/domain/entities/service_category.dart';
import '../../../catalog/presentation/widgets/service_icons.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.category,
    required this.index,
    required this.onTap,
  });

  final ServiceCategory category;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 168,
      child: HekiCard(
        onTap: onTap,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PulseIconBadge(icon: iconForKey(category.iconKey), index: index),
            const SizedBox(height: 16),
            Text(
              localizedCatalogLabel(context, category.name),
              style: text.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              localizedCatalogDescription(context, category.description),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
