import 'package:PiliPlus/utils/liquid_glass_utils.dart';
import 'package:liquid_glass_native/liquid_glass_native.dart';
import 'package:material_ui/material_ui.dart';

class GlassFab extends StatelessWidget {
  const GlassFab({
    super.key,
    required this.sfSymbol,
    required this.onPressed,
    required this.fallback,
    this.tooltip,
    this.size = 56,
    this.iconSize = 22,
    this.tint,
    this.iconColor,
    this.borderRadius,
    this.fallbackIcon = Icons.star,
  });

  final String sfSymbol;
  final VoidCallback? onPressed;
  final Widget fallback;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color? tint;
  final Color? iconColor;
  final double? borderRadius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlassUtils.isActive) {
      return fallback;
    }
    Widget child = LiquidGlassIconButton(
      sfSymbol: sfSymbol,
      onPressed: onPressed,
      size: size,
      iconSize: iconSize,
      tint: tint,
      iconColor: iconColor,
      borderRadius: borderRadius,
      fallbackIcon: fallbackIcon,
    );
    if (tooltip != null) {
      child = Semantics(
        label: tooltip,
        button: true,
        child: child,
      );
    }
    return child;
  }
}

class GlassExtendedFab extends StatelessWidget {
  const GlassExtendedFab({
    super.key,
    required this.label,
    required this.onPressed,
    required this.fallback,
    this.leadingSymbol,
    this.trailingSymbol,
    this.tint,
    this.labelColor,
    this.borderRadius,
    this.tooltip,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget fallback;
  final String? leadingSymbol;
  final String? trailingSymbol;
  final Color? tint;
  final Color? labelColor;
  final double? borderRadius;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    if (!LiquidGlassUtils.isActive) {
      return fallback;
    }
    Widget child = LiquidGlassButton(
      label: label,
      onPressed: onPressed,
      leadingSymbol: leadingSymbol,
      trailingSymbol: trailingSymbol,
      tint: tint,
      labelColor: labelColor,
      borderRadius: borderRadius,
    );
    if (tooltip != null) {
      child = Semantics(
        label: tooltip,
        button: true,
        child: child,
      );
    }
    return child;
  }
}
