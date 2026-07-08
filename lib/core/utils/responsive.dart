import 'package:flutter/material.dart';

/// Desktop-oriented breakpoints for adapting layout to window/monitor width.
/// This app targets Windows desktop only, so these are wider than typical
/// mobile-first breakpoints — they cover a small laptop window up through a
/// wide/ultrawide monitor.
class Breakpoints {
  Breakpoints._();

  /// Below this, chrome collapses to its most compact form (icon-only nav,
  /// stacked toolbars, single-column forms).
  static const double compact = 860;

  /// Below this, use medium-density layouts (fewer columns than the full
  /// desktop layout, but not fully stacked).
  static const double medium = 1180;

  /// Page content stops growing wider than this on large monitors and is
  /// centered instead, so forms/tables don't stretch into unreadable widths.
  static const double maxContentWidth = 1600;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  bool get isCompactWidth => screenWidth < Breakpoints.compact;
  bool get isMediumWidth =>
      screenWidth >= Breakpoints.compact && screenWidth < Breakpoints.medium;
}

/// Centers [child] and caps its width on large monitors, while letting it
/// use the full available width on smaller windows.
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Clamps a dialog's preferred [maxWidth]/[maxHeight] so it always fits
/// within the current window, shrinking on small desktop windows instead of
/// overflowing.
BoxConstraints dialogConstraints(
  BuildContext context, {
  required double maxWidth,
  required double maxHeight,
  double margin = 48,
}) {
  final size = MediaQuery.sizeOf(context);
  return BoxConstraints(
    maxWidth: maxWidth.clamp(0, size.width - margin).toDouble(),
    maxHeight: maxHeight.clamp(0, size.height - margin).toDouble(),
  );
}
