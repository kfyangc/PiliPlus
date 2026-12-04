import 'package:PiliPlus/common/widgets/liquid_glass/glass_tab_bar.dart';
import 'package:PiliPlus/models/common/dynamic/dynamic_badge_mode.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/utils/liquid_glass_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_native/liquid_glass_native.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(LiquidGlassUtils.resetTestOverrides);

  group('NavigationBarType SF Symbols', () {
    test('every navigation bar item has non-empty SF Symbols', () {
      for (final type in NavigationBarType.values) {
        expect(type.sfSymbol.trim(), isNotEmpty);
        expect(type.selectedSfSymbol.trim(), isNotEmpty);
      }
      expect(NavigationBarType.home.sfSymbol, 'house');
      expect(NavigationBarType.home.selectedSfSymbol, 'house.fill');
      expect(NavigationBarType.dynamics.sfSymbol, 'sparkles');
      expect(NavigationBarType.dynamics.selectedSfSymbol, 'sparkles');
      expect(NavigationBarType.mine.sfSymbol, 'person');
      expect(NavigationBarType.mine.selectedSfSymbol, 'person.fill');
    });
  });

  testWidgets('GlassTabBar returns fallback cleanly when inactive', (
    tester,
  ) async {
    LiquidGlassUtils.setTestOverrides(isSupported: false, isActive: false);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: GlassTabBar(
            items: NavigationBarType.values,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            dynCount: 3,
            dynamicBadgeMode: DynamicBadgeMode.number,
            fallback: const Text('fallback-tab-bar'),
          ),
        ),
      ),
    );

    expect(find.text('fallback-tab-bar'), findsOneWidget);
    expect(find.byType(LiquidGlassTabBar), findsNothing);
  });
}
