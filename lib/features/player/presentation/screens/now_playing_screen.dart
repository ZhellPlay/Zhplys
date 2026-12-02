import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/utils/format_duration.dart';
import '../../../../data/models/song.dart';
import '../../providers/player_provider.dart';
import '../../../favorite/providers/favorite_provider.dart';
import '../../services/audio_player_service.dart';

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> {
  Color _bgColor = AppColors.bg;
  Song? _lastSong;

  Future<void> _updatePalette(Song song) async {
    if (_lastSong?.id == song.id) return;
    _lastSong = song;
    try {
      final palette = await PaletteGenerator.fromImageProvider(
        CachedNetworkImageProvider(song.thumbnailUrl),
        maximumColorCount: 6,
      );
      final dominant = palette.dominantColor?.color ??
          palette.darkMutedColor?.color ??
          AppColors.bg;
      if (mounted) {
        setState(() {
          _bgColor = Color.lerp(dominant, AppColors.bg, 0.7) ?? AppColors.bg;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _bgColor = AppColors.bg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = ref.watch(currentSongProvider);
    final isPlaying = ref.watch(isPlayingProvider);
    final positionAsync = ref.watch(positionProvider);
    final durationAsync = ref.watch(durationProvider);
    final shuffle = ref.watch(shuffleProvider);
    final repeat = ref.watch(repeatModeProvider);
    final controller = ref.watch(playerControllerProvider);
    final isFavoriteAsync = song != null
        ? ref.watch(isFavoriteProvider(song.id))
        : const AsyncValue.data(false);

    if (song != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updatePalette(song);
      });
    }

    if (song == null) {
      return Scaffold(
        backgroundColor: AppColors.background(context),
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(LucideIcons.chevronDown),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Text(
            'Tidak ada lagu yang diputar',
            style: TextStyle(color: AppColors.textMuted(context)),
          ),
        ),
      );
    }

    final position = positionAsync.value ?? Duration.zero;
    final duration =
        durationAsync.value ?? Duration(seconds: song.durationSeconds);
    final progress = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Column(
                  children: [
                    const Spacer(flex: 1),
                    _buildCover(song),
                    const Spacer(flex: 1),
                    _buildInfo(song, isFavoriteAsync),
                    const SizedBox(height: AppSpacing.xl),
                    _buildSeekBar(progress, position, duration, controller),
                    const SizedBox(height: AppSpacing.xl),
                    _buildControls(isPlaying, shuffle, repeat, controller),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(LucideIcons.chevronDown),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              'Sedang Diputar',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildCover(Song song) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.cover),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.cover),
          child: CachedNetworkImage(
            imageUrl: song.thumbnailUrl,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: AppColors.surface),
            errorWidget: (_, __, ___) => Container(
              color: AppColors.surface,
              child: const Icon(LucideIcons.music,
                  size: 64, color: AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(Song song, AsyncValue<bool> isFavoriteAsync) {
    final isFavorite = isFavoriteAsync.value ?? false;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                song.title,
                style: AppTextStyles.display,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                song.channel,
                style: AppTextStyles.body
                    .copyWith(color: AppColors.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            ref.read(favoritesProvider.notifier).toggle(song.id);
          },
          icon: Icon(
            LucideIcons.heart,
            color: isFavorite ? AppColors.accent : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSeekBar(
    double progress,
    Duration position,
    Duration duration,
    PlayerController controller,
  ) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: progress,
            onChanged: (value) {
              final newPos = Duration(
                milliseconds: (value * duration.inMilliseconds).round(),
              );
              controller.seek(newPos);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatDuration(position), style: AppTextStyles.caption),
              Text(formatDuration(duration), style: AppTextStyles.caption),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(
    bool isPlaying,
    bool shuffle,
    RepeatMode repeat,
    PlayerController controller,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          onPressed: () => controller.toggleShuffle(),
          icon: Icon(
            LucideIcons.shuffle,
            color: shuffle ? AppColors.accent : AppColors.textSecondary,
          ),
        ),
        IconButton(
          onPressed: () => controller.previous(),
          icon: const Icon(LucideIcons.skipBack, size: 28),
        ),
        GestureDetector(
          onTap: () => controller.togglePlayPause(),
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
            child: AnimatedSwitcher(
              duration: AppMotion.micro,
              child: Icon(
                isPlaying ? LucideIcons.pause : LucideIcons.play,
                key: ValueKey(isPlaying),
                size: 28,
                color: AppColors.bg,
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () => controller.next(),
          icon: const Icon(LucideIcons.skipForward, size: 28),
        ),
        IconButton(
          onPressed: () => controller.cycleRepeat(),
          icon: Icon(
            repeat == RepeatMode.one
                ? LucideIcons.repeat1
                : LucideIcons.repeat,
            color: repeat != RepeatMode.off
                ? AppColors.accent
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
