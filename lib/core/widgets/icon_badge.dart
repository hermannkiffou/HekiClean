import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pastille d'icône : carré arrondi bleu marine + icône blanche
/// (or + icône blanche quand [highlighted]).
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.size = 52,
    this.highlighted = false,
    this.glow = 0,
  });

  final IconData icon;
  final double size;
  final bool highlighted;

  /// Intensité (0 → 1) du passage à l'or, utilisée par l'animation.
  final double glow;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseBg = isDark ? AppColors.darkSurfaceHigh : AppColors.navy;
    final baseFg = isDark ? AppColors.gold : Colors.white;
    final t = highlighted ? 1.0 : glow.clamp(0.0, 1.0);

    return Transform.scale(
      scale: 1 + 0.12 * t,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Color.lerp(baseBg, AppColors.gold, t),
          borderRadius: BorderRadius.circular(size * 0.31),
        ),
        child: Icon(
          icon,
          size: size * 0.48,
          color: Color.lerp(baseFg, AppColors.ink, t),
        ),
      ),
    );
  }
}

/// Icône qui s'illumine à tour de rôle (cycle de 2 s, 0,5 s entre deux cartes),
/// comme l'animation « pulse » du site Heki Africa.
class PulseIconBadge extends StatefulWidget {
  const PulseIconBadge({
    super.key,
    required this.icon,
    required this.index,
    this.size = 52,
  });

  final IconData icon;
  final int index;
  final double size;

  @override
  State<PulseIconBadge> createState() => _PulseIconBadgeState();
}

class _PulseIconBadgeState extends State<PulseIconBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return IconBadge(icon: widget.icon, size: widget.size);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final phase = (_controller.value - widget.index * 0.25) % 1.0;
        final t = phase < 0 ? phase + 1 : phase;
        // Pic à 12 % du cycle, largeur ≈ 10 %.
        final glow = math.max(0.0, 1 - (t - 0.12).abs() / 0.10);
        return IconBadge(icon: widget.icon, size: widget.size, glow: glow);
      },
    );
  }
}
