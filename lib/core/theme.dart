import 'package:flutter/material.dart';

class RexColors {
  static const violet = Color(0xFF8B5CF6);
  static const pink = Color(0xFFF9E8F2);
  static const lavender = Color(0xFFECE7F7);
  static const ink = Color(0xFF14101F);
  static const cardWhite = Color(0xF2FFFFFF);
}

BoxDecoration rexCard({double radius = 24, Color color = RexColors.cardWhite}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 18, offset: const Offset(0, 6)),
      ],
    );

ThemeData rexTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: RexColors.violet, brightness: Brightness.light),
      scaffoldBackgroundColor: RexColors.pink,
      fontFamilyFallback: const ['PingFang SC'],
    );
