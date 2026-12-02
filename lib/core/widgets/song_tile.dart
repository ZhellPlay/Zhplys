import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../data/models/song.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget? trailing;
  final bool isPlaying;

  const SongTile({
    super.key,
    required this.song,
    this.onTap,
    this.onLongPress,
    this.trailing,
    this.isPlaying = false,
  });

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.surfaceColor(context);
    final muted = AppColors.textMuted(context);

    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: CachedNetworkImage(
          imageUrl: song.thumbnailUrl,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            width: 52,
            height: 52,
            color: surface,
          ),
          errorWidget: (_, __, ___) => Container(
            width: 52,
            height: 52,
            color: surface,
            child: Icon(LucideIcons.music, color: muted),
          ),
        ),
      ),
      title: Text(
        song.title,
        style: AppTextStyles.body.copyWith(
          color: isPlaying ? AppColors.accent : AppColors.text(context),
          fontWeight: isPlaying ? FontWeight.w600 : FontWeight.normal,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${song.channel} · ${song.durationFormatted}',
        style: AppTextStyles.caption.copyWith(color: muted),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: trailing,
    );
  }
}
