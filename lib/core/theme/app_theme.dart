import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          onPrimary: AppColors.bg,
          error: AppColors.error,
        ),
        textTheme: TextTheme(
          displayLarge: AppTextStyles.display,
          titleLarge: AppTextStyles.title,
          bodyMedium: AppTextStyles.body,
          bodySmall: AppTextStyles.caption,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: AppTextStyles.title,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.accent,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.bg,
          elevation: 0,
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: AppColors.accent,
          inactiveTrackColor: AppColors.surface,
          thumbColor: AppColors.accent,
          overlayColor: AppColors.accent.withOpacity(0.2),
          trackHeight: 3,
        ),
        dividerColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surface,
          contentTextStyle: AppTextStyles.body,
          actionTextColor: AppColors.accent,
        ),
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.bgLight,
        colorScheme: const ColorScheme.light(
          primary: AppColors.accent,
          surface: AppColors.surfaceLight,
          onSurface: AppColors.textPrimaryLight,
          onPrimary: AppColors.bg,
          error: AppColors.error,
        ),
        textTheme: TextTheme(
          displayLarge:
              AppTextStyles.display.copyWith(color: AppColors.textPrimaryLight),
          titleLarge:
              AppTextStyles.title.copyWith(color: AppColors.textPrimaryLight),
          bodyMedium:
              AppTextStyles.body.copyWith(color: AppColors.textPrimaryLight),
          bodySmall: AppTextStyles.caption
              .copyWith(color: AppColors.textSecondaryLight),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.bgLight,
          elevation: 0,
          centerTitle: false,
          titleTextStyle:
              AppTextStyles.title.copyWith(color: AppColors.textPrimaryLight),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          iconTheme: const IconThemeData(color: AppColors.textPrimaryLight),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.surfaceLight,
          selectedItemColor: AppColors.accent,
          unselectedItemColor: AppColors.textSecondaryLight,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.bg,
          elevation: 0,
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: AppColors.accent,
          inactiveTrackColor: AppColors.dividerLight,
          thumbColor: AppColors.accent,
          overlayColor: AppColors.accent.withOpacity(0.2),
          trackHeight: 3,
        ),
        dividerColor: AppColors.dividerLight,
        iconTheme: const IconThemeData(color: AppColors.textPrimaryLight),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surfaceLight,
          contentTextStyle:
              AppTextStyles.body.copyWith(color: AppColors.textPrimaryLight),
          actionTextColor: AppColors.accent,
        ),
      );
}
