import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/song.dart';
import '../../../core/constants/providers.dart';

final librarySongsProvider =
    StateNotifierProvider<LibraryNotifier, AsyncValue<List<Song>>>((ref) {
  return LibraryNotifier(ref);
});

class LibraryNotifier extends StateNotifier<AsyncValue<List<Song>>> {
  final Ref _ref;

  LibraryNotifier(this._ref) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final songs = await _ref.read(songRepositoryProvider).getAllSongs();
      state = AsyncValue.data(songs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<Song?> addSong(String url) async {
    final song = await _ref.read(songRepositoryProvider).addSongFromUrl(url);
    if (song != null) await load();
    return song;
  }

  Future<void> deleteSong(String id) async {
    await _ref.read(songRepositoryProvider).deleteSong(id);
    await load();
  }

  Future<List<Song>> search(String query) async {
    if (query.trim().isEmpty) {
      return state.value ?? [];
    }
    return _ref.read(songRepositoryProvider).searchSongs(query);
  }
}

final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredSongsProvider = Provider<AsyncValue<List<Song>>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final library = ref.watch(librarySongsProvider);
  if (query.trim().isEmpty) return library;
  return library.when(
    data: (songs) {
      final lower = query.toLowerCase();
      return AsyncValue.data(
        songs
            .where((s) =>
                s.title.toLowerCase().contains(lower) ||
                s.channel.toLowerCase().contains(lower))
            .toList(),
      );
    },
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});
