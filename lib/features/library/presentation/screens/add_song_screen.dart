import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../data/models/song.dart';
import '../../../../core/constants/providers.dart';
import '../../providers/library_provider.dart';

class AddSongScreen extends ConsumerStatefulWidget {
  const AddSongScreen({super.key});

  @override
  ConsumerState<AddSongScreen> createState() => _AddSongScreenState();
}

class _AddSongScreenState extends ConsumerState<AddSongScreen> {
  final _controller = TextEditingController();
  Song? _preview;
  bool _loading = false;
  bool _alreadyExists = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.trim().isNotEmpty) {
      _controller.text = data.text!.trim();
      setState(() {});
    }
  }

  Future<void> _previewSong() async {
    final url = _controller.text.trim();
    if (url.isEmpty) {
      setState(() => _error = 'Masukkan link YouTube');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _preview = null;
      _alreadyExists = false;
    });
    try {
      final repo = ref.read(songRepositoryProvider);
      final existingId = _extractVideoId(url);
      if (existingId != null) {
        final existing = await repo.getSongById(existingId);
        if (existing != null) {
          setState(() {
            _preview = existing;
            _alreadyExists = true;
            _loading = false;
          });
          return;
        }
      }
      final song = await repo.addSongFromUrl(url);
      if (song == null) {
        setState(() {
          _error = 'Gagal mengambil metadata. Pastikan link valid.';
          _loading = false;
        });
        return;
      }
      setState(() {
        _preview = song;
        _alreadyExists = false;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Terjadi kesalahan. Coba lagi.';
        _loading = false;
      });
    }
  }

  String? _extractVideoId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    return uri.queryParameters['v'];
  }

  Future<void> _save() async {
    if (_preview == null) return;
    await ref.read(librarySongsProvider.notifier).load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _alreadyExists
                ? 'Lagu sudah ada di library'
                : 'Lagu berhasil ditambahkan',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.surfaceColor(context);
    final muted = AppColors.textMuted(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Lagu'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              style: AppTextStyles.body.copyWith(color: AppColors.text(context)),
              decoration: InputDecoration(
                hintText: 'Tempel link YouTube di sini',
                hintStyle: AppTextStyles.body.copyWith(color: muted),
                filled: true,
                fillColor: surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(AppSpacing.lg),
                suffixIcon: IconButton(
                  icon: Icon(LucideIcons.clipboard, color: muted),
                  onPressed: _pasteFromClipboard,
                ),
              ),
              onSubmitted: (_) => _previewSong(),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _loading ? null : _previewSong,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: AppColors.bg,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.bg),
                    )
                  : const Text('Pratinjau'),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _error!,
                style: AppTextStyles.caption.copyWith(color: AppColors.error),
                textAlign: TextAlign.center,
              ),
            ],
            if (_preview != null) ...[
              const SizedBox(height: AppSpacing.xl),
              _buildPreview(_preview!),
              if (_alreadyExists) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Lagu ini sudah ada di library',
                  style: AppTextStyles.caption.copyWith(color: muted),
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.bg,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                ),
                child: Text(_alreadyExists ? 'Kembali ke Library' : 'Simpan ke Library'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(Song song) {
    final surface = AppColors.surfaceColor(context);
    final bg = AppColors.background(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.chip),
            child: CachedNetworkImage(
              imageUrl: song.thumbnailUrl,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                width: 72,
                height: 72,
                color: bg,
              ),
              errorWidget: (_, __, ___) => Container(
                width: 72,
                height: 72,
                color: bg,
                child: const Icon(LucideIcons.music),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  style: AppTextStyles.title
                      .copyWith(color: AppColors.text(context)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  song.channel,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textMuted(context)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  song.durationFormatted,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.textMuted(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
