import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class BubbleNavItem {
  const BubbleNavItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

/// Barre de navigation « bulles » : l'onglet actif s'élargit et affiche son
/// libellé, les autres restent des pastilles rondes.
///
/// Inspirée du package `animated_bubble_navigation_bar` (MIT, Ahmed Lashari),
/// réécrite pour fonctionner avec go_router (la barre ne gère pas les écrans).
///
/// Les couleurs suivent la charte Heki ; pour un autre rendu, passer les
/// paramètres `containerColor`, `unselectedColor`, `unselectedIconColor`,
/// `selectedColor` et `selectedForegroundColor`.
class BubbleNavBar extends StatelessWidget {
  const BubbleNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.containerColor,
    this.unselectedColor,
    this.unselectedIconColor,
    this.selectedColor,
    this.selectedForegroundColor,
  });

  final List<BubbleNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color? containerColor;
  final Color? unselectedColor;
  final Color? unselectedIconColor;
  final Color? selectedColor;
  final Color? selectedForegroundColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final container = containerColor ?? AppColors.paper;
    final unselected = unselectedColor ?? AppColors.cream;
    final unselectedIcon = unselectedIconColor ?? AppColors.navy;
    final selected = selectedColor ?? AppColors.navy;
    final selectedFg = selectedForegroundColor ?? Colors.white;

    return Center(
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: container,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: isDark ? 0.5 : 0.28),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++)
                _Bubble(
                  item: items[i],
                  selected: i == selectedIndex,
                  onTap: () => onSelected(i),
                  background: i == selectedIndex ? selected : unselected,
                  foreground: i == selectedIndex ? selectedFg : unselectedIcon,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.background,
    required this.foreground,
  });

  final BubbleNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;

  static const _duration = Duration(milliseconds: 320);
  static const _curve = Curves.easeOutCubic;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: _duration,
          curve: _curve,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 22 : 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? (item.selectedIcon ?? item.icon) : item.icon,
                size: 26,
                color: foreground,
              ),
              AnimatedSize(
                duration: _duration,
                curve: _curve,
                alignment: Alignment.centerLeft,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: sp(16),
                            fontWeight: FontWeight.w700,
                            color: foreground,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
