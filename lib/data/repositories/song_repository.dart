import '../models/song.dart';
import '../sources/local/song_local_source.dart';
import '../sources/remote/youtube_source.dart';

class SongRepository {
  final SongLocalSource _local;
  final YoutubeSource _remote;

  SongRepository(this._local, this._remote);

  Future<List<Song>> getAllSongs() => _local.getAllSongs();

  Future<Song?> getSongById(String id) => _local.getSongById(id);

  Future<Song?> addSongFromUrl(String url) async {
    final song = await _remote.extractMetadata(url);
    if (song == null) return null;
    final existing = await _local.getSongById(song.id);
    if (existing != null) return existing;
    await _local.saveSong(song);
    return song;
  }

  Future<void> deleteSong(String id) => _local.deleteSong(id);

  Future<bool> isFavorite(String songId) => _local.isFavorite(songId);

  Future<void> toggleFavorite(String songId) => _local.toggleFavorite(songId);

  Future<List<Song>> getFavorites() => _local.getFavorites();

  Future<void> addToHistory(String songId) => _local.addToHistory(songId);

  Future<List<Song>> getRecentlyPlayed({int limit = 20}) =>
      _local.getRecentlyPlayed(limit: limit);

  Future<List<Song>> searchSongs(String query) => _local.searchSongs(query);

  Future<String?> getAudioStreamUrl(String videoId) =>
      _remote.getAudioStreamUrl(videoId);
}
