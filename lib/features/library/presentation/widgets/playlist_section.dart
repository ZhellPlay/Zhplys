import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/playlist.dart';

class PlaylistSection extends StatelessWidget {
  final AsyncValue<List<Playlist>> playlistsAsync;
  final void Function(String playlistId) onOpenPlaylist;
  final VoidCallback onCreatePlaylist;

  const PlaylistSection({
    super.key,
    required this.playlistsAsync,
    required this.onOpenPlaylist,
    required this.onCreatePlaylist,
  });

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.surfaceColor(context);
    final textColor = AppColors.text(context);
    final muted = AppColors.textMuted(context);

    return playlistsAsync.when(
      data: (playlists) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Playlist',
                      style: AppTextStyles.title.copyWith(color: textColor)),
                  IconButton(
                    onPressed: onCreatePlaylist,
                    icon: Icon(LucideIcons.plus, size: 20, color: textColor),
                  ),
                ],
              ),
            ),
            if (playlists.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'Belum ada playlist',
                  style: AppTextStyles.caption.copyWith(color: muted),
                ),
              )
            else
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  itemCount: playlists.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final playlist = playlists[index];
                    return GestureDetector(
                      onTap: () => onOpenPlaylist(playlist.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Center(
                          child: Text(
                            playlist.name,
                            style:
                                AppTextStyles.body.copyWith(color: textColor),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
