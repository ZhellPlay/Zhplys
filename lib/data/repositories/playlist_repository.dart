import '../models/playlist.dart';
import '../models/song.dart';
import '../sources/local/song_local_source.dart';

class PlaylistRepository {
  final SongLocalSource _local;

  PlaylistRepository(this._local);

  Future<List<Playlist>> getAllPlaylists() => _local.getAllPlaylists();

  Future<Playlist?> getPlaylistById(String id) => _local.getPlaylistById(id);

  Future<Playlist> createPlaylist(String name) async {
    final playlist = Playlist(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      songIds: [],
      createdAt: DateTime.now(),
    );
    await _local.savePlaylist(playlist);
    return playlist;
  }

  Future<void> deletePlaylist(String id) => _local.deletePlaylist(id);

  Future<void> renamePlaylist(String id, String newName) =>
      _local.renamePlaylist(id, newName);

  Future<void> addSongToPlaylist(String playlistId, String songId) =>
      _local.addSongToPlaylist(playlistId, songId);

  Future<void> removeSongFromPlaylist(String playlistId, String songId) =>
      _local.removeSongFromPlaylist(playlistId, songId);

  Future<List<Song>> getSongsInPlaylist(String playlistId) async {
    final playlist = await _local.getPlaylistById(playlistId);
    if (playlist == null) return [];
    final songs = <Song>[];
    for (final id in playlist.songIds) {
      final song = await _local.getSongById(id);
      if (song != null) songs.add(song);
    }
    return songs;
  }
}
