import 'package:PiliPlus/utils/liquid_glass_utils.dart';
import 'package:liquid_glass_native/liquid_glass_native.dart';
import 'package:material_ui/material_ui.dart';

class GlassThemeWrapper extends StatelessWidget {
  const GlassThemeWrapper({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlassUtils.isActive) {
      return child;
    }
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return LiquidGlassTheme(
      data: LiquidGlassThemeData(
        brightness: theme.brightness,
        labelColor: colorScheme.onSurface,
        iconColor: colorScheme.onSurface,
      ),
      child: child,
    );
  }
}
