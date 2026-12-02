import '../../models/song.dart';
import '../../models/playlist.dart';
import '../../models/history_entry.dart';
import 'hive_boxes.dart';

class SongLocalSource {
  Future<List<Song>> getAllSongs() async {
    return HiveBoxes.songsBox.values.toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
  }

  Future<Song?> getSongById(String id) async {
    return HiveBoxes.songsBox.get(id);
  }

  Future<void> saveSong(Song song) async {
    await HiveBoxes.songsBox.put(song.id, song);
  }

  Future<void> deleteSong(String id) async {
    await HiveBoxes.songsBox.delete(id);
    await HiveBoxes.favoritesBox.delete(id);
    final historyBox = HiveBoxes.historyBox;
    final keysToDelete = <dynamic>[];
    for (final key in historyBox.keys) {
      final entry = historyBox.get(key);
      if (entry?.songId == id) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await historyBox.delete(key);
    }
    final playlistsBox = HiveBoxes.playlistsBox;
    for (final playlist in playlistsBox.values) {
      if (playlist.songIds.contains(id)) {
        playlist.songIds.remove(id);
        await playlistsBox.put(playlist.id, playlist);
      }
    }
  }

  Future<bool> isFavorite(String songId) async {
    return HiveBoxes.favoritesBox.get(songId) ?? false;
  }

  Future<void> toggleFavorite(String songId) async {
    final current = await isFavorite(songId);
    if (current) {
      await HiveBoxes.favoritesBox.delete(songId);
    } else {
      await HiveBoxes.favoritesBox.put(songId, true);
    }
  }

  Future<List<Song>> getFavorites() async {
    final favoriteIds = HiveBoxes.favoritesBox.keys.cast<String>().toList();
    final songs = <Song>[];
    for (final id in favoriteIds) {
      final song = HiveBoxes.songsBox.get(id);
      if (song != null) songs.add(song);
    }
    return songs;
  }

  Future<void> addToHistory(String songId) async {
    final entry = HistoryEntry(songId: songId, playedAt: DateTime.now());
    await HiveBoxes.historyBox.add(entry);
    if (HiveBoxes.historyBox.length > 50) {
      final keys = HiveBoxes.historyBox.keys.toList();
      await HiveBoxes.historyBox.delete(keys.first);
    }
  }

  Future<List<Song>> getRecentlyPlayed({int limit = 20}) async {
    final entries = HiveBoxes.historyBox.values.toList()
      ..sort((a, b) => b.playedAt.compareTo(a.playedAt));
    final seen = <String>{};
    final songs = <Song>[];
    for (final entry in entries) {
      if (seen.contains(entry.songId)) continue;
      seen.add(entry.songId);
      final song = HiveBoxes.songsBox.get(entry.songId);
      if (song != null) {
        songs.add(song);
        if (songs.length >= limit) break;
      }
    }
    return songs;
  }

  Future<List<Song>> searchSongs(String query) async {
    final lower = query.toLowerCase();
    return HiveBoxes.songsBox.values
        .where((s) =>
            s.title.toLowerCase().contains(lower) ||
            s.channel.toLowerCase().contains(lower))
        .toList();
  }

  Future<List<Playlist>> getAllPlaylists() async {
    return HiveBoxes.playlistsBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<Playlist?> getPlaylistById(String id) async {
    return HiveBoxes.playlistsBox.get(id);
  }

  Future<void> savePlaylist(Playlist playlist) async {
    await HiveBoxes.playlistsBox.put(playlist.id, playlist);
  }

  Future<void> deletePlaylist(String id) async {
    await HiveBoxes.playlistsBox.delete(id);
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    final playlist = HiveBoxes.playlistsBox.get(playlistId);
    if (playlist == null) return;
    if (!playlist.songIds.contains(songId)) {
      playlist.songIds.add(songId);
      await HiveBoxes.playlistsBox.put(playlistId, playlist);
    }
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final playlist = HiveBoxes.playlistsBox.get(playlistId);
    if (playlist == null) return;
    playlist.songIds.remove(songId);
    await HiveBoxes.playlistsBox.put(playlistId, playlist);
  }

  Future<void> renamePlaylist(String id, String newName) async {
    final playlist = HiveBoxes.playlistsBox.get(id);
    if (playlist == null) return;
    playlist.name = newName;
    await HiveBoxes.playlistsBox.put(id, playlist);
  }

  Future<T?> getSetting<T>(String key) async {
    return HiveBoxes.settingsBox.get(key) as T?;
  }

  Future<void> setSetting(String key, dynamic value) async {
    await HiveBoxes.settingsBox.put(key, value);
  }
}
