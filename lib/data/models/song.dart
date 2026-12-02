import 'package:hive/hive.dart';

part 'song.g.dart';

@HiveType(typeId: 0)
class Song extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String channel;

  @HiveField(3)
  final String thumbnailUrl;

  @HiveField(4)
  final int durationSeconds;

  @HiveField(5)
  final DateTime addedAt;

  Song({
    required this.id,
    required this.title,
    required this.channel,
    required this.thumbnailUrl,
    required this.durationSeconds,
    required this.addedAt,
  });

  String get durationFormatted {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'channel': channel,
        'thumbnailUrl': thumbnailUrl,
        'durationSeconds': durationSeconds,
        'addedAt': addedAt.toIso8601String(),
      };

  factory Song.fromJson(Map<String, dynamic> json) => Song(
        id: json['id'] as String,
        title: json['title'] as String,
        channel: json['channel'] as String,
        thumbnailUrl: json['thumbnailUrl'] as String,
        durationSeconds: json['durationSeconds'] as int,
        addedAt: DateTime.parse(json['addedAt'] as String),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Song && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
