import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import 'data/sources/local/hive_boxes.dart';
import 'core/constants/providers.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await HiveBoxes.init();

  final container = ProviderContainer();

  await AudioService.init(
    builder: () => container.read(audioPlayerServiceProvider),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.zhplys.audio',
      androidNotificationChannelName: 'Zhplys Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ZhplysApp(),
    ),
  );
}
