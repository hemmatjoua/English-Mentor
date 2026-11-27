import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static bool isCompact(BuildContext context) => width(context) < 370;
  static bool isTablet(BuildContext context) => width(context) >= 600;

  static EdgeInsets pagePadding(BuildContext context) {
    final w = width(context);
    if (w >= 900) return const EdgeInsets.symmetric(horizontal: 64, vertical: 20);
    if (w >= 600) return const EdgeInsets.symmetric(horizontal: 32, vertical: 18);
    if (w < 360) return const EdgeInsets.symmetric(horizontal: 12, vertical: 12);
    return const EdgeInsets.all(16);
  }

  static double fontScale(BuildContext context, double base) {
    final w = width(context);
    if (w < 350) return base * 0.92;
    if (w >= 600) return base * 1.08;
    return base;
  }
}
