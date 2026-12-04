import 'package:PiliPlus/common/widgets/liquid_glass/glass_fab.dart';
import 'package:PiliPlus/common/widgets/liquid_glass/glass_surface.dart';
import 'package:PiliPlus/common/widgets/liquid_glass/glass_tab_bar.dart';
import 'package:PiliPlus/common/widgets/liquid_glass/glass_theme_wrapper.dart';
import 'package:PiliPlus/models/common/dynamic/dynamic_badge_mode.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/utils/liquid_glass_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_native/liquid_glass_native.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(LiquidGlassUtils.resetTestOverrides);

  group('LiquidGlassUtils.parseMajorVersion', () {
    test('parses valid version strings', () {
      expect(LiquidGlassUtils.parseMajorVersion('26.0'), 26);
      expect(LiquidGlassUtils.parseMajorVersion('26.1.2'), 26);
      expect(LiquidGlassUtils.parseMajorVersion('18.6'), 18);
      expect(LiquidGlassUtils.parseMajorVersion('14'), 14);
      expect(LiquidGlassUtils.parseMajorVersion(' 26.3 '), 26);
    });

    test('returns 0 for empty or invalid version strings', () {
      expect(LiquidGlassUtils.parseMajorVersion(''), 0);
      expect(LiquidGlassUtils.parseMajorVersion('   '), 0);
      expect(LiquidGlassUtils.parseMajorVersion('abc'), 0);
      expect(LiquidGlassUtils.parseMajorVersion('v26.0'), 0);
      expect(LiquidGlassUtils.parseMajorVersion('.26'), 0);
    });
  });

  group('LiquidGlassUtils overrides and active state', () {
    test('override and reset control isSupported and isActive', () async {
      await LiquidGlassUtils.init();
      expect(LiquidGlassUtils.isSupported, isFalse);

      LiquidGlassUtils.setTestOverrides(isSupported: true, isActive: false);
      expect(LiquidGlassUtils.isSupported, isTrue);
      expect(LiquidGlassUtils.isActive, isFalse);

      LiquidGlassUtils.setTestOverrides(isSupported: true, isActive: true);
      expect(LiquidGlassUtils.isSupported, isTrue);
      expect(LiquidGlassUtils.isActive, isTrue);

      LiquidGlassUtils.resetTestOverrides();
      expect(LiquidGlassUtils.isSupported, isFalse);
      LiquidGlassUtils.setTestOverrides(isActive: false);
      expect(LiquidGlassUtils.isActive, isFalse);
    });
  });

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

  group('Liquid Glass widgets when inactive', () {
    setUp(() {
      LiquidGlassUtils.setTestOverrides(isSupported: false, isActive: false);
    });

    testWidgets('GlassThemeWrapper returns child directly without LiquidGlassTheme',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: GlassThemeWrapper(
            child: Text('plain-child'),
          ),
        ),
      );

      expect(find.text('plain-child'), findsOneWidget);
      expect(find.byType(LiquidGlassTheme), findsNothing);
    });

    testWidgets('GlassSurface returns exact fallback widget', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GlassSurface(
              borderRadius: 25,
              fallback: Text('fallback-surface'),
              child: Text('glass-child'),
            ),
          ),
        ),
      );

      expect(find.text('fallback-surface'), findsOneWidget);
      expect(find.text('glass-child'), findsNothing);
      expect(find.byType(LiquidGlassContainer), findsNothing);
    });

    testWidgets('GlassFab returns exact fallback widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: GlassFab(
              sfSymbol: 'arrowshape.turn.up.left',
              onPressed: () {},
              fallback: const FloatingActionButton(
                onPressed: null,
                child: Icon(Icons.reply),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.reply), findsOneWidget);
      expect(find.byType(LiquidGlassIconButton), findsNothing);
    });

    testWidgets('GlassExtendedFab returns exact fallback widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: GlassExtendedFab(
              label: '播放全部',
              leadingSymbol: 'play.fill',
              onPressed: () {},
              fallback: const FloatingActionButton.extended(
                onPressed: null,
                label: Text('播放全部'),
                icon: Icon(Icons.playlist_play),
              ),
            ),
          ),
        ),
      );

      expect(find.text('播放全部'), findsOneWidget);
      expect(find.byIcon(Icons.playlist_play), findsOneWidget);
      expect(find.byType(LiquidGlassButton), findsNothing);
    });

    testWidgets('GlassTabBar returns fallback cleanly when inactive',
        (tester) async {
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
  });

  group('GlassThemeWrapper when active', () {
    testWidgets('syncs theme brightness and foreground colors', (tester) async {
      LiquidGlassUtils.setTestOverrides(isSupported: true, isActive: true);
      late LiquidGlassThemeData capturedTheme;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: GlassThemeWrapper(
            child: Builder(
              builder: (context) {
                capturedTheme = LiquidGlassTheme.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(find.byType(LiquidGlassTheme), findsOneWidget);
      expect(capturedTheme.brightness, Brightness.dark);
      expect(capturedTheme.labelColor, isNotNull);
      expect(capturedTheme.iconColor, isNotNull);
    });
  });
}
