import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Petit badge « eyebrow » au-dessus des titres (fond or doux, texte majuscule).
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.onDark});

  final String text;

  /// Force le style « fond sombre ». Par défaut, suit le thème.
  final bool? onDark;

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: dark ? Colors.white.withValues(alpha: 0.12) : AppColors.gold,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Outfit',
          fontSize: sp(11.5),
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
          color: dark ? Colors.white : AppColors.ink,
        ),
      ),
    );
  }
}
