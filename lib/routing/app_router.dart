import 'package:flutter/material.dart';
import '../features/library/presentation/screens/library_screen.dart';
import '../features/library/presentation/screens/add_song_screen.dart';
import '../features/player/presentation/screens/now_playing_screen.dart';
import '../features/playlist/presentation/screens/playlist_detail_screen.dart';
import '../features/favorite/presentation/screens/favorite_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/player/presentation/widgets/mini_player.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  final _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  void _openNowPlaying() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => const NowPlayingScreen(),
        fullscreenDialog: true,
      ),
    );
  }

  void _openAddSong() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddSongScreen()),
    );
  }

  void _openPlaylist(String playlistId) {
    Navigator.of(_navigatorKeys[0].currentContext!).push(
      MaterialPageRoute(
        builder: (_) => PlaylistDetailScreen(
          playlistId: playlistId,
          onOpenNowPlaying: _openNowPlaying,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          Navigator(
            key: _navigatorKeys[0],
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => LibraryScreen(
                onOpenNowPlaying: _openNowPlaying,
                onOpenAddSong: _openAddSong,
                onOpenPlaylist: _openPlaylist,
              ),
            ),
          ),
          Navigator(
            key: _navigatorKeys[1],
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => FavoriteScreen(onOpenNowPlaying: _openNowPlaying),
            ),
          ),
          Navigator(
            key: _navigatorKeys[2],
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => const SettingsScreen(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(onTap: _openNowPlaying),
          BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              if (index == _currentIndex) {
                _navigatorKeys[index].currentState?.popUntil((r) => r.isFirst);
              } else {
                setState(() => _currentIndex = index);
              }
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(LucideIcons.library),
                label: 'Library',
              ),
              BottomNavigationBarItem(
                icon: Icon(LucideIcons.heart),
                label: 'Favorit',
              ),
              BottomNavigationBarItem(
                icon: Icon(LucideIcons.settings),
                label: 'Pengaturan',
              ),
            ],
            backgroundColor: theme.bottomNavigationBarTheme.backgroundColor,
            selectedItemColor: theme.bottomNavigationBarTheme.selectedItemColor,
            unselectedItemColor:
                theme.bottomNavigationBarTheme.unselectedItemColor,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
          ),
        ],
      ),
    );
  }
}
