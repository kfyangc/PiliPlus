import 'package:PiliPlus/utils/liquid_glass_utils.dart';
import 'package:liquid_glass_native/liquid_glass_native.dart';
import 'package:material_ui/material_ui.dart';

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    required this.fallback,
    this.tint,
    this.borderRadius,
    this.onTap,
  });

  final Widget child;
  final Widget fallback;
  final Color? tint;
  final double? borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlassUtils.isActive) {
      return fallback;
    }
    return LiquidGlassContainer(
      tint: tint,
      borderRadius: borderRadius,
      onPressed: onTap,
      child: child,
    );
  }
}
