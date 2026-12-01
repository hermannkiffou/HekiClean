import 'package:flutter/material.dart';

/// Logo Heki Clean (image officielle).
///
/// Le fond jaune du logo reste lisible en thème clair comme en thème sombre :
/// [light] est conservé pour les appels existants et pointe vers la même
/// variante.
class HekiLogo extends StatelessWidget {
  const HekiLogo({super.key, this.size = 64, this.light = false});

  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      light ? 'assets/images/app_logo_light.png' : 'assets/images/app_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Heki Clean',
    );
  }
}
