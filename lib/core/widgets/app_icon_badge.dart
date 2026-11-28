import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Rounded square icon container used across quick-access tiles and action rows.
class AppIconBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final double size;
  final double iconSize;
  final double borderRadius;

  const AppIconBadge({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    this.size = 40,
    this.iconSize = 20,
    this.borderRadius = 11,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = context.isDarkMode
        ? iconColor.withValues(alpha: 0.18)
        : backgroundColor;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(icon, color: iconColor, size: iconSize),
    );
  }
}

/// Circular outlined icon button used in top bars and section headers.
class AppCircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;
  final double iconSize;

  const AppCircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.size = 38,
    this.iconSize = 19,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: context.surfaceColor,
      shape: CircleBorder(side: BorderSide(color: context.borderColor)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: context.textPrimary),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
