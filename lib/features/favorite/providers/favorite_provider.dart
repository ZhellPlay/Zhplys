import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/song.dart';
import '../../../core/constants/providers.dart';

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, AsyncValue<List<Song>>>((ref) {
  return FavoritesNotifier(ref);
});

class FavoritesNotifier extends StateNotifier<AsyncValue<List<Song>>> {
  final Ref _ref;

  FavoritesNotifier(this._ref) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final songs = await _ref.read(songRepositoryProvider).getFavorites();
      state = AsyncValue.data(songs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggle(String songId) async {
    await _ref.read(songRepositoryProvider).toggleFavorite(songId);
    await load();
  }

  Future<bool> isFavorite(String songId) async {
    return _ref.read(songRepositoryProvider).isFavorite(songId);
  }
}

final isFavoriteProvider = FutureProvider.family<bool, String>((ref, songId) {
  return ref.read(songRepositoryProvider).isFavorite(songId);
});
