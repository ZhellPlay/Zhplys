import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../data/models/song.dart';
import '../../../core/constants/providers.dart';
import '../services/audio_player_service.dart';

final playerSnapshotProvider = StreamProvider<PlayerSnapshot>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return service.snapshotStream;
});

final playerStateProvider = StreamProvider<PlayerState>((ref) {
  return ref.watch(audioPlayerServiceProvider).playerStateStream;
});

final positionProvider = StreamProvider<Duration>((ref) {
  return ref.watch(audioPlayerServiceProvider).positionStream;
});

final durationProvider = StreamProvider<Duration?>((ref) {
  return ref.watch(audioPlayerServiceProvider).durationStream;
});

final currentSongProvider = Provider<Song?>((ref) {
  final snap = ref.watch(playerSnapshotProvider);
  return snap.when(
    data: (s) => s.currentSong,
    loading: () => ref.watch(audioPlayerServiceProvider).currentSong,
    error: (_, __) => null,
  );
});

final isPlayingProvider = Provider<bool>((ref) {
  final snap = ref.watch(playerSnapshotProvider);
  return snap.when(
    data: (s) => s.isPlaying,
    loading: () => false,
    error: (_, __) => false,
  );
});

final shuffleProvider = Provider<bool>((ref) {
  final snap = ref.watch(playerSnapshotProvider);
  return snap.when(
    data: (s) => s.isShuffle,
    loading: () => false,
    error: (_, __) => false,
  );
});

final repeatModeProvider = Provider<RepeatMode>((ref) {
  final snap = ref.watch(playerSnapshotProvider);
  return snap.when(
    data: (s) => s.repeatMode,
    loading: () => RepeatMode.off,
    error: (_, __) => RepeatMode.off,
  );
});

class PlayerController {
  final AudioPlayerService _service;

  PlayerController(this._service);

  Future<bool> playSong(Song song, {List<Song>? queue, int? index}) {
    return _service.playSong(song, queue: queue, index: index);
  }

  Future<void> playPlaylist(List<Song> songs, {int startIndex = 0}) =>
      _service.playPlaylist(songs, startIndex: startIndex);

  Future<void> play() => _service.play();
  Future<void> pause() => _service.pause();
  Future<void> togglePlayPause() => _service.togglePlayPause();

  Future<void> seek(Duration position) => _service.seek(position);
  Future<void> next() => _service.skipToNext();
  Future<void> previous() => _service.skipToPrevious();
  void toggleShuffle() => _service.toggleShuffle();
  void cycleRepeat() => _service.cycleRepeatMode();
}

final playerControllerProvider = Provider<PlayerController>((ref) {
  return PlayerController(ref.watch(audioPlayerServiceProvider));
});
