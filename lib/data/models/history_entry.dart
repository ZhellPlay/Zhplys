import 'package:hive/hive.dart';

part 'history_entry.g.dart';

@HiveType(typeId: 2)
class HistoryEntry extends HiveObject {
  @HiveField(0)
  final String songId;

  @HiveField(1)
  final DateTime playedAt;

  HistoryEntry({
    required this.songId,
    required this.playedAt,
  });

  Map<String, dynamic> toJson() => {
        'songId': songId,
        'playedAt': playedAt.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        songId: json['songId'] as String,
        playedAt: DateTime.parse(json['playedAt'] as String),
      );
}
