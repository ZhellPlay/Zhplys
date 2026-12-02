import 'package:flutter/material.dart';

class AppColors {

  static const Color bg = Color(0xFF0F0F0F);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color textPrimary = Color(0xFFF5F5F0);
  static const Color textSecondary = Color(0xFF8A8A85);
  static const Color accent = Color(0xFFC8E600);
  static const Color error = Color(0xFFFF5252);
  static const Color overlay = Color(0x66000000);


  static const Color bgLight = Color(0xFFF5F5F0);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF0F0F0F);
  static const Color textSecondaryLight = Color(0xFF8A8A85);
  static const Color dividerLight = Color(0xFFE0E0E0);

  static Color background(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? bg : bgLight;

  static Color surfaceColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? surface : surfaceLight;

  static Color text(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? textPrimary
          : textPrimaryLight;

  static Color textMuted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? textSecondary
          : textSecondaryLight;

  static Color divider(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? surface : dividerLight;
}
