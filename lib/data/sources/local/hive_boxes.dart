import 'package:hive_flutter/hive_flutter.dart';
import '../../models/song.dart';
import '../../models/playlist.dart';
import '../../models/history_entry.dart';

class HiveBoxes {
  static const String songs = 'songs';
  static const String playlists = 'playlists';
  static const String history = 'history';
  static const String favorites = 'favorites';
  static const String settings = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SongAdapter());
    Hive.registerAdapter(PlaylistAdapter());
    Hive.registerAdapter(HistoryEntryAdapter());
    await Hive.openBox<Song>(songs);
    await Hive.openBox<Playlist>(playlists);
    await Hive.openBox<HistoryEntry>(history);
    await Hive.openBox<bool>(favorites);
    await Hive.openBox(settings);
  }

  static Box<Song> get songsBox => Hive.box<Song>(songs);
  static Box<Playlist> get playlistsBox => Hive.box<Playlist>(playlists);
  static Box<HistoryEntry> get historyBox => Hive.box<HistoryEntry>(history);
  static Box<bool> get favoritesBox => Hive.box<bool>(favorites);
  static Box get settingsBox => Hive.box(settings);
}
