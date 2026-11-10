import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';

/// Navigation item model for [IosNativeTabBar].
class IosNavItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;

  const IosNavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}

/// Native iOS Bottom Navigation Bar adhering strictly to Apple's Human Interface Guidelines (HIG).
class IosNativeTabBar extends StatelessWidget implements PreferredSizeWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<IosNavItem> items;
  final Color? backgroundColor;
  final Color? activeColor;
  final Color? inactiveColor;
  final double iconSize;

  const IosNativeTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.activeColor,
    this.inactiveColor,
    this.iconSize = 28.0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(50.0);

  @override
  Widget build(BuildContext context) {
    final isDark = (CupertinoTheme.maybeBrightnessOf(context) ??
            Theme.of(context).brightness) ==
        Brightness.dark;

    final barBg = backgroundColor ??
        (isDark ? AppColors.darkGlassBackground : AppColors.lightGlassBackground);

    final activeCl = activeColor ?? AppColors.primary;
    final inactiveCl = inactiveColor ??
        (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted);

    return CupertinoTabBar(
      currentIndex: currentIndex,
      onTap: (index) {
        HapticFeedback.selectionClick();
        onTap(index);
      },
      activeColor: activeCl,
      inactiveColor: inactiveCl,
      backgroundColor: barBg,
      iconSize: iconSize,
      border: Border(
        top: BorderSide(
          color: isDark
              ? AppColors.pureWhite.withValues(alpha: 0.2)
              : AppColors.pitchBlack.withValues(alpha: 0.2),
          width: 0.0,
        ),
      ),
      items: items.map((item) {
        return BottomNavigationBarItem(
          icon: Icon(item.icon),
          activeIcon: Icon(item.activeIcon ?? item.icon),
          label: item.label,
        );
      }).toList(),
    );
  }
}
