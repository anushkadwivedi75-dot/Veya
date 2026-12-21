import 'package:flutter/material.dart';

/// Responsive helpers ensuring VEYA adapts cleanly from small Android phones
/// (320-360dp) up through large phones, foldables, and tablets.
class Responsive {
  Responsive._();

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 380;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 680;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1024;

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1024) return 32;
    if (width >= 680) return 24;
    if (width < 360) return 14;
    return 18;
  }

  static int gridColumns(BuildContext context, {int compact = 2, int tablet = 3, int desktop = 4}) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1024) return desktop;
    if (width >= 680) return tablet;
    return compact;
  }

  static double maxContentWidth(BuildContext context) =>
      isTablet(context) ? 920 : double.infinity;
}

class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.padding,
    this.maxWidth,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? Responsive.maxContentWidth(context),
        ),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: hPad),
          child: child,
        ),
      ),
    );
  }
}
