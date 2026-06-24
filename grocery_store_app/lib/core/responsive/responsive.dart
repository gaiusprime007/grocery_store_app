import 'package:flutter/widgets.dart';

/// Lightweight responsive helpers — no external package required.
///
/// Breakpoints follow common Material guidance:
///   mobile  < 600 | tablet 600–1023 | desktop ≥ 1024
class Responsive {
  Responsive._();

  static const double mobileMax = 600;
  static const double tabletMax = 1024;

  static bool isMobile(BuildContext c) =>
      MediaQuery.sizeOf(c).width < mobileMax;
  static bool isTablet(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    return w >= mobileMax && w < tabletMax;
  }

  static bool isDesktop(BuildContext c) =>
      MediaQuery.sizeOf(c).width >= tabletMax;

  /// Pick a value by breakpoint, falling back to the nearest smaller one.
  static T value<T>(
    BuildContext c, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(c)) return desktop ?? tablet ?? mobile;
    if (isTablet(c)) return tablet ?? mobile;
    return mobile;
  }

  /// Columns for a product/grid layout based on width.
  static int gridColumns(BuildContext c) =>
      value(c, mobile: 2, tablet: 3, desktop: 4);

  /// Horizontal page padding that grows with screen size.
  static double pagePadding(BuildContext c) =>
      value(c, mobile: 16, tablet: 24, desktop: 32);

  /// Caps content width on large screens so lines/forms stay readable.
  static double maxContentWidth(BuildContext c) =>
      value(c, mobile: double.infinity, tablet: 720, desktop: 1100);
}

/// Builder that exposes the active breakpoint without manual MediaQuery calls.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, BoxConstraints constraints)
  builder;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (ctx, constraints) => builder(ctx, constraints));
}
