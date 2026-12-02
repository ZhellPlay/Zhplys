import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/playlist.dart';
import '../../../data/models/song.dart';
import '../../../core/constants/providers.dart';

final playlistsProvider =
    StateNotifierProvider<PlaylistsNotifier, AsyncValue<List<Playlist>>>((ref) {
  return PlaylistsNotifier(ref);
});

class PlaylistsNotifier extends StateNotifier<AsyncValue<List<Playlist>>> {
  final Ref _ref;

  PlaylistsNotifier(this._ref) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final list = await _ref.read(playlistRepositoryProvider).getAllPlaylists();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<Playlist> create(String name) async {
    final playlist =
        await _ref.read(playlistRepositoryProvider).createPlaylist(name);
    await load();
    return playlist;
  }

  Future<void> delete(String id) async {
    await _ref.read(playlistRepositoryProvider).deletePlaylist(id);
    await load();
  }

  Future<void> rename(String id, String newName) async {
    await _ref.read(playlistRepositoryProvider).renamePlaylist(id, newName);
    await load();
  }

  Future<void> addSong(String playlistId, String songId) async {
    await _ref
        .read(playlistRepositoryProvider)
        .addSongToPlaylist(playlistId, songId);
    await load();
  }

  Future<void> removeSong(String playlistId, String songId) async {
    await _ref
        .read(playlistRepositoryProvider)
        .removeSongFromPlaylist(playlistId, songId);
    await load();
  }
}

final playlistSongsProvider =
    FutureProvider.family<List<Song>, String>((ref, playlistId) async {
  return ref.read(playlistRepositoryProvider).getSongsInPlaylist(playlistId);
});
