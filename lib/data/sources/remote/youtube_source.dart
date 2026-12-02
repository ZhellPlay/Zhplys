import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../../models/song.dart';

class YoutubeSource {
  YoutubeExplode? _yt;

  YoutubeExplode get _client {
    _yt ??= YoutubeExplode();
    return _yt!;
  }

  Future<Song?> extractMetadata(String url) async {
    try {
      final videoId = VideoId.parseVideoId(url);
      if (videoId == null) return null;
      final video = await _client.videos.get(videoId);
      return Song(
        id: video.id.value,
        title: video.title,
        channel: video.author,
        thumbnailUrl: video.thumbnails.highResUrl,
        durationSeconds: video.duration?.inSeconds ?? 0,
        addedAt: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Returns a playable audio URL or null.
  Future<String?> getAudioStreamUrl(String videoId) async {
    final clientsToTry = <List<YoutubeApiClient>>[
      [YoutubeApiClient.ios],
      [YoutubeApiClient.androidVr],
      [YoutubeApiClient.safari],
      [YoutubeApiClient.mediaConnect],
    ];

    for (final clients in clientsToTry) {
      try {
        final manifest = await _client.videos.streams.getManifest(
          videoId,
          ytClients: clients,
        );

        // Prefer audio-only, sorted by bitrate (try mid/high first)
        final audioList = manifest.audioOnly.toList()
          ..sort((a, b) => b.bitrate.compareTo(a.bitrate));

        for (final stream in audioList) {
          final url = stream.url.toString();
          if (url.isNotEmpty && url.startsWith('http')) {
            return url;
          }
        }

        // Fallback to muxed
        final muxedList = manifest.muxed.toList()
          ..sort((a, b) => b.bitrate.compareTo(a.bitrate));
        for (final stream in muxedList) {
          final url = stream.url.toString();
          if (url.isNotEmpty && url.startsWith('http')) {
            return url;
          }
        }
      } catch (_) {
        continue;
      }
    }

    // Last attempt with default client
    try {
      final manifest = await _client.videos.streams.getManifest(videoId);
      if (manifest.audioOnly.isNotEmpty) {
        return manifest.audioOnly.first.url.toString();
      }
      if (manifest.muxed.isNotEmpty) {
        return manifest.muxed.first.url.toString();
      }
    } catch (_) {}

    return null;
  }

  void dispose() {
    _yt?.close();
    _yt = null;
  }
}
