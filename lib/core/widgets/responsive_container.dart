import 'package:flutter/material.dart';

import '../config/app_config.dart';

/// Dynamically adapts content width and horizontal padding across
/// small phones, large phones, tablets, and landscape orientations.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppConfig.maxContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPad = constraints.maxWidth >= 600 ? 24.0 : 16.0;
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: padding ??
                  EdgeInsets.symmetric(horizontal: horizontalPad),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
