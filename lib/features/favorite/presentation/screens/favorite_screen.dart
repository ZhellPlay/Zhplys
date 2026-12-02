import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/song_tile.dart';
import '../../providers/favorite_provider.dart';
import '../../../player/providers/player_provider.dart';

class FavoriteScreen extends ConsumerWidget {
  final VoidCallback onOpenNowPlaying;

  const FavoriteScreen({super.key, required this.onOpenNowPlaying});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);
    final controller = ref.watch(playerControllerProvider);
    final currentSong = ref.watch(currentSongProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Favorit', style: AppTextStyles.title),
      ),
      body: favoritesAsync.when(
        data: (songs) {
          if (songs.isEmpty) {
            return const EmptyState(
              icon: LucideIcons.heart,
              title: 'Belum ada favorit',
              subtitle:
                  'Tandai lagu dengan ikon hati untuk menambahkannya di sini.',
            );
          }
          return ListView.builder(
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              return SongTile(
                song: song,
                isPlaying: currentSong?.id == song.id,
                onTap: () async {
                  final ok = await controller.playSong(song, queue: songs, index: index);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Gagal memutar lagu. Coba lagu lain atau cek koneksi.')),
                    );
                    return;
                  }
                  onOpenNowPlaying();
                },
                trailing: IconButton(
                  icon: const Icon(LucideIcons.heart, color: AppColors.accent),
                  onPressed: () {
                    ref.read(favoritesProvider.notifier).toggle(song.id);
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
