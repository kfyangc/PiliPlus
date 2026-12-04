import 'dart:math' as math;

import 'package:PiliPlus/models/common/dynamic/dynamic_badge_mode.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/utils/liquid_glass_utils.dart';
import 'package:liquid_glass_native/liquid_glass_native.dart';
import 'package:material_ui/material_ui.dart';

class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.brightness,
    this.tint,
    this.dynCount = 0,
    this.dynamicBadgeMode = DynamicBadgeMode.number,
    this.fallback,
  });

  final List<NavigationBarType> items;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Brightness? brightness;
  final Color? tint;
  final int dynCount;
  final DynamicBadgeMode dynamicBadgeMode;
  final Widget? fallback;

  String? _resolveBadge(NavigationBarType type) {
    if (type != .dynamics || dynCount <= 0 || dynamicBadgeMode == .hidden) {
      return null;
    }
    return switch (dynamicBadgeMode) {
      .hidden => null,
      .point => '',
      .number => dynCount > 99 ? '99+' : dynCount.toString(),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlassUtils.isActive) {
      return fallback ?? const SizedBox.shrink();
    }

    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final tabItems = <TabItem>[
      for (int i = 0; i < items.length; i++)
        TabItem(
          label: items[i].label,
          sfSymbol: i == selectedIndex
              ? items[i].selectedSfSymbol
              : items[i].sfSymbol,
          badge: _resolveBadge(items[i]),
        ),
    ];

    final badgeKey = tabItems.map((e) => e.badge ?? '').join('|');

    // Pin the native UITabBarController view to the bottom edge so iOS 26
    // resolves the home-indicator safe-area inset automatically.
    return SizedBox(
      height: math.max(100.0, 66.0 + bottomInset),
      child: Align(
        alignment: .bottomCenter,
        child: LiquidGlassTabBar(
          key: ValueKey('${badgeKey}_${tint?.toARGB32()}'),
          items: tabItems,
          currentIndex: selectedIndex,
          onTap: onDestinationSelected,
          brightness: brightness,
          tint: tint,
        ),
      ),
    );
  }
}
