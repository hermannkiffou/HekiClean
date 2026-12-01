import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'heki_loader.dart';

enum HekiButtonVariant { primary, gold, blue, outline }

/// Bouton pilule dans le style du site Heki Africa.
///
/// Pendant le [loading], le bouton disparaît et le [HekiLoader] (PulsingGrid)
/// prend exactement sa place.
class HekiButton extends StatelessWidget {
  const HekiButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = HekiButtonVariant.primary,
    this.icon,
    this.expanded = true,
    this.loading = false,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final HekiButtonVariant variant;
  final IconData? icon;
  final bool expanded;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 21), const SizedBox(width: 10)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );

    final Widget button;
    if (variant == HekiButtonVariant.outline) {
      button = OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(minimumSize: Size(0, height)),
        child: content,
      );
    } else {
      final background = switch (variant) {
        HekiButtonVariant.gold => AppColors.gold,
        HekiButtonVariant.blue => AppColors.navy,
        _ => scheme.primary,
      };
      final foreground = switch (variant) {
        HekiButtonVariant.gold => AppColors.ink,
        HekiButtonVariant.blue => Colors.white,
        _ => scheme.onPrimary,
      };
      button = FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withValues(alpha: 0.4),
          disabledForegroundColor: foreground.withValues(alpha: 0.7),
          minimumSize: Size(0, height),
        ),
        child: content,
      );
    }

    final loaderColor = switch (variant) {
      HekiButtonVariant.gold => AppColors.gold,
      HekiButtonVariant.blue => AppColors.navy,
      _ => isDark ? AppColors.gold : AppColors.navy,
    };

    final Widget current = loading
        ? SizedBox(
            key: const ValueKey('loader'),
            height: height,
            width: expanded ? double.infinity : height,
            child: Center(
              child: HekiLoader(size: height * 0.46, color: loaderColor),
            ),
          )
        : KeyedSubtree(key: const ValueKey('button'), child: button);

    return SizedBox(
      width: expanded ? double.infinity : null,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: current,
      ),
    );
  }
}
