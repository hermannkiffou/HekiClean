import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../theme/app_colors.dart';

/// Indicateur de chargement unique de l'app : SpinKit « PulsingGrid ».
class HekiLoader extends StatelessWidget {
  const HekiLoader({super.key, this.size = 52, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SpinKitPulsingGrid(
      color: color ?? (isDark ? AppColors.gold : AppColors.navy),
      size: size,
    );
  }
}
