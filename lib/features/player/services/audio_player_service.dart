import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../../../data/models/song.dart';
import '../../../data/repositories/song_repository.dart';

enum RepeatMode { off, all, one }

class PlayerSnapshot {
  final Song? currentSong;
  final List<Song> queue;
  final int currentIndex;
  final bool isShuffle;
  final RepeatMode repeatMode;
  final bool isPlaying;

  const PlayerSnapshot({
    this.currentSong,
    this.queue = const [],
    this.currentIndex = -1,
    this.isShuffle = false,
    this.repeatMode = RepeatMode.off,
    this.isPlaying = false,
  });

  PlayerSnapshot copyWith({
    Song? currentSong,
    List<Song>? queue,
    int? currentIndex,
    bool? isShuffle,
    RepeatMode? repeatMode,
    bool? isPlaying,
  }) {
    return PlayerSnapshot(
      currentSong: currentSong ?? this.currentSong,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isShuffle: isShuffle ?? this.isShuffle,
      repeatMode: repeatMode ?? this.repeatMode,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }
}

class AudioPlayerService extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  final SongRepository _songRepository;

  List<Song> _songQueue = [];
  int _currentIndex = -1;
  bool _shuffle = false;
  RepeatMode _repeatMode = RepeatMode.off;
  List<int> _shuffleOrder = [];
  int _shuffleIndex = 0;

  final _snapshotController = StreamController<PlayerSnapshot>.broadcast();
  StreamSubscription<PlaybackEvent>? _eventSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

  AudioPlayerService(this._songRepository) {
    _eventSubscription = _player.playbackEventStream.listen(_broadcastState);
    _durationSubscription = _player.durationStream.listen((duration) {
      if (mediaItem.value != null && duration != null) {
        mediaItem.add(mediaItem.value!.copyWith(duration: duration));
      }
    });
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _onCompleted();
      }
    });
    _player.playingStream.listen((_) => _emitSnapshot());

    Future.microtask(_emitSnapshot);
  }

  Stream<PlayerSnapshot> get snapshotStream => _snapshotController.stream;

  PlayerSnapshot get snapshot => PlayerSnapshot(
        currentSong: currentSong,
        queue: List.unmodifiable(_songQueue),
        currentIndex: _currentIndex,
        isShuffle: _shuffle,
        repeatMode: _repeatMode,
        isPlaying: _player.playing,
      );

  Song? get currentSong {
    if (_currentIndex < 0 || _currentIndex >= _songQueue.length) return null;
    return _songQueue[_currentIndex];
  }

  List<Song> get songQueue => List.unmodifiable(_songQueue);
  int get currentIndex => _currentIndex;
  bool get isShuffle => _shuffle;
  RepeatMode get repeatMode => _repeatMode;
  bool get isPlaying => _player.playing;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Duration get position => _player.position;
  Duration? get duration => _player.duration;

  void _emitSnapshot() {
    if (!_snapshotController.isClosed) {
      _snapshotController.add(snapshot);
    }
  }

  Future<bool> playSong(Song song, {List<Song>? queue, int? index}) async {
    if (queue != null) {
      _songQueue = List.from(queue);
      _currentIndex = index ?? _songQueue.indexWhere((s) => s.id == song.id);
      if (_currentIndex < 0) _currentIndex = 0;
    } else {
      final existingIndex = _songQueue.indexWhere((s) => s.id == song.id);
      if (existingIndex >= 0) {
        _currentIndex = existingIndex;
      } else {
        _songQueue = [song];
        _currentIndex = 0;
      }
    }
    if (_shuffle) _rebuildShuffleOrder();
    return await _loadAndPlay(_songQueue[_currentIndex]);
  }

  Future<void> playPlaylist(List<Song> songs, {int startIndex = 0}) async {
    if (songs.isEmpty) return;
    _songQueue = List.from(songs);
    _currentIndex = startIndex.clamp(0, songs.length - 1);
    if (_shuffle) _rebuildShuffleOrder();
    await _loadAndPlay(_songQueue[_currentIndex]);
  }

  Future<bool> _loadAndPlay(Song song) async {
    final streamUrl = await _songRepository.getAudioStreamUrl(song.id);
    if (streamUrl == null || streamUrl.isEmpty) {
      _emitSnapshot();
      return false;
    }

    final item = MediaItem(
      id: song.id,
      title: song.title,
      artist: song.channel,
      artUri: Uri.tryParse(song.thumbnailUrl),
      duration: Duration(seconds: song.durationSeconds),
    );
    mediaItem.add(item);

    try {
      // Use AudioSource with headers — many YouTube streams reject plain setUrl
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(streamUrl),
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Referer': 'https://www.youtube.com/',
            'Origin': 'https://www.youtube.com',
          },
        ),
      );
      await _player.play();
      await _songRepository.addToHistory(song.id);
      _broadcastState(_player.playbackEvent);
      _emitSnapshot();
      return true;
    } catch (_) {
      // Fallback: try plain setUrl
      try {
        await _player.setUrl(streamUrl);
        await _player.play();
        await _songRepository.addToHistory(song.id);
        _broadcastState(_player.playbackEvent);
        _emitSnapshot();
        return true;
      } catch (_) {
        _emitSnapshot();
        return false;
      }
    }
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
    _emitSnapshot();
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    if (_shuffle) {
      _rebuildShuffleOrder();
    }
    _broadcastState(_player.playbackEvent);
    _emitSnapshot();
  }

  void cycleRepeatMode() {
    switch (_repeatMode) {
      case RepeatMode.off:
        _repeatMode = RepeatMode.all;
        break;
      case RepeatMode.all:
        _repeatMode = RepeatMode.one;
        break;
      case RepeatMode.one:
        _repeatMode = RepeatMode.off;
        break;
    }
    _broadcastState(_player.playbackEvent);
    _emitSnapshot();
  }

  void _rebuildShuffleOrder() {
    _shuffleOrder = List.generate(_songQueue.length, (i) => i)..shuffle();
    _shuffleIndex = _shuffleOrder.indexOf(_currentIndex);
    if (_shuffleIndex < 0) _shuffleIndex = 0;
  }

  Future<void> _onCompleted() async {
    if (_repeatMode == RepeatMode.one) {
      await _player.seek(Duration.zero);
      await _player.play();
      return;
    }
    await skipToNext();
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(playbackState.value.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: _currentIndex,
    ));
  }

  @override
  Future<void> play() async {
    await _player.play();
    _emitSnapshot();
  }

  @override
  Future<void> pause() async {
    await _player.pause();
    _emitSnapshot();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async {
    if (_songQueue.isEmpty) return;
    int nextIndex;
    if (_shuffle) {
      _shuffleIndex = (_shuffleIndex + 1) % _shuffleOrder.length;
      nextIndex = _shuffleOrder[_shuffleIndex];
    } else {
      nextIndex = _currentIndex + 1;
      if (nextIndex >= _songQueue.length) {
        if (_repeatMode == RepeatMode.all) {
          nextIndex = 0;
        } else {
          return;
        }
      }
    }
    _currentIndex = nextIndex;
    await _loadAndPlay(_songQueue[_currentIndex]);
  }

  @override
  Future<void> skipToPrevious() async {
    if (_songQueue.isEmpty) return;
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    int prevIndex;
    if (_shuffle) {
      _shuffleIndex = (_shuffleIndex - 1) % _shuffleOrder.length;
      if (_shuffleIndex < 0) _shuffleIndex = _shuffleOrder.length - 1;
      prevIndex = _shuffleOrder[_shuffleIndex];
    } else {
      prevIndex = _currentIndex - 1;
      if (prevIndex < 0) {
        if (_repeatMode == RepeatMode.all) {
          prevIndex = _songQueue.length - 1;
        } else {
          await _player.seek(Duration.zero);
          return;
        }
      }
    }
    _currentIndex = prevIndex;
    await _loadAndPlay(_songQueue[_currentIndex]);
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
    _emitSnapshot();
  }

  Future<void> disposePlayer() async {
    await _eventSubscription?.cancel();
    await _durationSubscription?.cancel();
    await _snapshotController.close();
    await _player.dispose();
  }
}
