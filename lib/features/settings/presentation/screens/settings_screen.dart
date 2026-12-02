import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final textColor = AppColors.text(context);
    final muted = AppColors.textMuted(context);
    final surface = AppColors.surfaceColor(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Pengaturan', style: AppTextStyles.title),
      ),
      body: ListView(
        children: [
          const SizedBox(height: AppSpacing.lg),
          ListTile(
            leading: Icon(
              isDark ? LucideIcons.moon : LucideIcons.sun,
              color: textColor,
            ),
            title: Text('Tema Gelap', style: AppTextStyles.body.copyWith(color: textColor)),
            subtitle: Text(
              isDark ? 'Aktif' : 'Nonaktif',
              style: AppTextStyles.caption.copyWith(color: muted),
            ),
            trailing: Switch(
              value: isDark,
              activeColor: AppColors.accent,
              onChanged: (_) {
                ref.read(themeModeProvider.notifier).toggle();
              },
            ),
          ),
          Divider(height: 1, color: surface),
          ListTile(
            leading: Icon(LucideIcons.info, color: textColor),
            title: Text('Tentang', style: AppTextStyles.body.copyWith(color: textColor)),
            onTap: () => _showAbout(context),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    final surface = AppColors.surfaceColor(context);
    final textColor = AppColors.text(context);
    final muted = AppColors.textMuted(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        title: Text('Zhplys', style: AppTextStyles.title.copyWith(color: textColor)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spotify pribadi untuk audio dari YouTube.',
              style: AppTextStyles.body.copyWith(color: textColor),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Versi 1.0.0', style: AppTextStyles.caption.copyWith(color: muted)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Dibangun dengan Flutter.\nDesign DNA: Quiet Alive.',
              style: AppTextStyles.caption.copyWith(color: muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Tutup',
                style: AppTextStyles.body.copyWith(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }
}
