import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/song_tile.dart';
import '../../../../data/models/song.dart';
import '../../providers/library_provider.dart';
import '../../../player/providers/player_provider.dart';
import '../../../playlist/providers/playlist_provider.dart';
import '../../../history/providers/history_provider.dart';
import '../widgets/playlist_section.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  final VoidCallback onOpenNowPlaying;
  final VoidCallback onOpenAddSong;
  final void Function(String playlistId) onOpenPlaylist;

  const LibraryScreen({
    super.key,
    required this.onOpenNowPlaying,
    required this.onOpenAddSong,
    required this.onOpenPlaylist,
  });

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  @override
  Widget build(BuildContext context) {
    final songsAsync = ref.watch(filteredSongsProvider);
    final playlistsAsync = ref.watch(playlistsProvider);
    final recentAsync = ref.watch(recentlyPlayedProvider);
    final currentSong = ref.watch(currentSongProvider);
    final controller = ref.watch(playerControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Library', style: AppTextStyles.title),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: SongSearchDelegate(ref, widget.onOpenNowPlaying),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.onOpenAddSong,
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        onRefresh: () async {
          await ref.read(librarySongsProvider.notifier).load();
          await ref.read(playlistsProvider.notifier).load();
          await ref.read(recentlyPlayedProvider.notifier).load();
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: PlaylistSection(
                playlistsAsync: playlistsAsync,
                onOpenPlaylist: widget.onOpenPlaylist,
                onCreatePlaylist: () => _showCreatePlaylistDialog(context),
              ),
            ),
            SliverToBoxAdapter(
              child: recentAsync.when(
                data: (songs) {
                  if (songs.isEmpty) return const SizedBox.shrink();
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
                        child: Text('Baru Diputar', style: AppTextStyles.title),
                      ),
                      SizedBox(
                        height: 140,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                          itemCount: songs.length.clamp(0, 10),
                          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final song = songs[index];
                            return RecentCard(
                              song: song,
                              onTap: () async {
                                final ok = await controller.playSong(song, queue: songs, index: index);
                                if (!ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Gagal memutar lagu. Coba lagu lain atau cek koneksi.')),
                                  );
                                  return;
                                }
                                widget.onOpenNowPlaying();
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Text('Semua Lagu', style: AppTextStyles.title),
              ),
            ),
            songsAsync.when(
              data: (songs) {
                if (songs.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyLibraryState(onAdd: widget.onOpenAddSong),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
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
                          widget.onOpenNowPlaying();
                        },
                        onLongPress: () => _showSongOptions(context, song),
                        trailing: IconButton(
                          icon: const Icon(LucideIcons.moreVertical, size: 20),
                          onPressed: () => _showSongOptions(context, song),
                        ),
                      );
                    },
                    childCount: songs.length,
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
              ),
              error: (e, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text('Error: $e')),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceColor(context),
        title: Text('Buat Playlist', style: AppTextStyles.title),
        content: TextField(
          controller: nameController,
          autofocus: true,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: 'Nama playlist',
            hintStyle: AppTextStyles.caption,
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
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                await ref.read(playlistsProvider.notifier).create(name);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: Text('Buat', style: AppTextStyles.body.copyWith(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  void _showSongOptions(BuildContext context, Song song) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.listPlus),
              title: Text('Tambah ke Playlist', style: AppTextStyles.body),
              onTap: () {
                Navigator.pop(ctx);
                _showAddToPlaylist(context, song);
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.trash2, color: AppColors.error),
              title: Text('Hapus', style: AppTextStyles.body.copyWith(color: AppColors.error)),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(librarySongsProvider.notifier).deleteSong(song.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddToPlaylist(BuildContext context, Song song) {
    final playlists = ref.read(playlistsProvider).value ?? [];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text('Pilih Playlist', style: AppTextStyles.title),
            ),
            if (playlists.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text('Belum ada playlist', style: AppTextStyles.caption),
              )
            else
              ...playlists.map(
                (p) => ListTile(
                  title: Text(p.name, style: AppTextStyles.body),
                  onTap: () async {
                    await ref.read(playlistsProvider.notifier).addSong(p.id, song.id);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class RecentCard extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;

  const RecentCard({super.key, required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 110,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  song.thumbnailUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceColor(context),
                    child: const Icon(LucideIcons.music),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              song.title,
              style: AppTextStyles.caption.copyWith(color: AppColors.text(context)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class SongSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;
  final VoidCallback onOpenNowPlaying;

  SongSearchDelegate(this.ref, this.onOpenNowPlaying);

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: AppBarTheme(backgroundColor: AppColors.background(context)),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(LucideIcons.x),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(LucideIcons.arrowLeft),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final songs = ref.read(librarySongsProvider).value ?? [];
    final lower = query.toLowerCase();
    final filtered = query.isEmpty
        ? songs
        : songs
            .where((s) =>
                s.title.toLowerCase().contains(lower) ||
                s.channel.toLowerCase().contains(lower))
            .toList();
    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'Tidak ditemukan',
          style: TextStyle(color: AppColors.textMuted(context)),
        ),
      );
    }
    final controller = ref.read(playerControllerProvider);
    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final song = filtered[index];
        return SongTile(
          song: song,
          onTap: () async {
            final ok = await controller.playSong(song, queue: filtered, index: index);
            if (!ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Gagal memutar lagu. Coba lagu lain atau cek koneksi.')),
              );
              return;
            }
            close(context, '');
            onOpenNowPlaying();
          },
        );
      },
    );
  }
}
