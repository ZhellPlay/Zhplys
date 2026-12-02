import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/song_tile.dart';
import '../../providers/playlist_provider.dart';
import '../../../player/providers/player_provider.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  final String playlistId;
  final VoidCallback onOpenNowPlaying;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistId,
    required this.onOpenNowPlaying,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider).value ?? [];
    final matches = playlists.where((p) => p.id == playlistId);
    final playlist = matches.isEmpty ? null : matches.first;
    final songsAsync = ref.watch(playlistSongsProvider(playlistId));
    final controller = ref.watch(playerControllerProvider);
    final currentSong = ref.watch(currentSongProvider);

    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(LucideIcons.arrowLeft),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(child: Text('Playlist tidak ditemukan')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name, style: AppTextStyles.title),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.pencil),
            onPressed: () => _showRenameDialog(context, ref, playlist.id, playlist.name),
          ),
          IconButton(
            icon: const Icon(LucideIcons.trash2),
            onPressed: () => _confirmDelete(context, ref, playlist.id),
          ),
        ],
      ),
      body: songsAsync.when(
        data: (songs) {
          if (songs.isEmpty) {
            return EmptyState(
              icon: LucideIcons.listMusic,
              title: 'Playlist kosong',
              subtitle: 'Tambahkan lagu dari Library.',
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await controller.playPlaylist(songs);
                      onOpenNowPlaying();
                    },
                    icon: const Icon(LucideIcons.play),
                    label: const Text('Putar Semua'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.bg,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: songs.length,
                  itemBuilder: (context, index) {
                    final song = songs[index];
                    return SongTile(
                      song: song,
                      isPlaying: currentSong?.id == song.id,
                      onTap: () async {
                        await controller.playPlaylist(songs, startIndex: index);
                        onOpenNowPlaying();
                      },
                      trailing: IconButton(
                        icon: const Icon(LucideIcons.x, size: 18),
                        onPressed: () {
                          ref
                              .read(playlistsProvider.notifier)
                              .removeSong(playlistId, song.id);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    String id,
    String currentName,
  ) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceColor(context),
        title: Text('Ganti Nama', style: AppTextStyles.title),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background(context),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: AppTextStyles.body.copyWith(color: AppColors.textMuted(context))),
          ),
          TextButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                await ref.read(playlistsProvider.notifier).rename(id, name);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: Text('Simpan', style: AppTextStyles.body.copyWith(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceColor(context),
        title: Text('Hapus Playlist?', style: AppTextStyles.title),
        content: Text(
          'Playlist akan dihapus permanen.',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: AppTextStyles.body.copyWith(color: AppColors.textMuted(context))),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(playlistsProvider.notifier).delete(id);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                Navigator.of(context).pop();
              }
            },
            child: Text('Hapus', style: AppTextStyles.body.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
