import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/sources/local/song_local_source.dart';
import '../../data/sources/remote/youtube_source.dart';
import '../../data/repositories/song_repository.dart';
import '../../data/repositories/playlist_repository.dart';
import '../../features/player/services/audio_player_service.dart';

final songLocalSourceProvider = Provider<SongLocalSource>((ref) {
  return SongLocalSource();
});

final youtubeSourceProvider = Provider<YoutubeSource>((ref) {
  return YoutubeSource();
});

final songRepositoryProvider = Provider<SongRepository>((ref) {
  return SongRepository(
    ref.watch(songLocalSourceProvider),
    ref.watch(youtubeSourceProvider),
  );
});

final playlistRepositoryProvider = Provider<PlaylistRepository>((ref) {
  return PlaylistRepository(ref.watch(songLocalSourceProvider));
});

final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = AudioPlayerService(ref.watch(songRepositoryProvider));
  ref.onDispose(() => service.disposePlayer());
  return service;
});
