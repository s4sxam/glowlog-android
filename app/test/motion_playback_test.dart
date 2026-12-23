import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

class RecordingPlayer extends VideoPlayerPlatform {
  int nextId = 0;
  final players = <int, StreamController<VideoEvent>>{};
  final playing = <int>{};

  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = nextId++;
    players[id] = StreamController<VideoEvent>()
      ..add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(seconds: 8),
          size: const Size(720, 720),
        ),
      );
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => players[playerId]!.stream;
  @override
  Future<void> play(int playerId) async {
    playing.add(playerId);
  }

  @override
  Future<void> pause(int playerId) async {
    playing.remove(playerId);
  }

  @override
  Future<void> dispose(int playerId) async {
    playing.remove(playerId);
    await players.remove(playerId)?.close();
  }

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Widget buildView(int playerId) => const SizedBox.expand();
}

void main() {
  final before = VideoPlayerPlatform.instance;
  late RecordingPlayer player;
  setUp(() {
    player = RecordingPlayer();
    VideoPlayerPlatform.instance = player;
  });
  tearDown(() => VideoPlayerPlatform.instance = before);

  Widget screen({bool reduce = false}) => MaterialApp(
    theme: GlowTheme.light,
    home: MotionScope(
      motion: GlowMotion(reduce: reduce, ceremoniesEnabled: false),
      child: Scaffold(
        body: HowToMotion(
          step: CareStep(id: 'wash', title: 'Cleanse', type: 'Cleanser'),
        ),
      ),
    ),
  );

  testWidgets('playback resumes after the app returns to foreground', (
    tester,
  ) async {
    final binding = tester.binding;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(player.playing, {0});
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(player.playing, isEmpty);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(player.playing, {0});
  });

  testWidgets('turning on reduced motion stops playback', (tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(player.playing, {0});
    await tester.pumpWidget(screen(reduce: true));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(player.playing, isEmpty);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(player.playing, {1});
  });

  test(
    'washing hands on its own does not start a facial cleanser sequence',
    () {
      final step = CareStep(id: 'hands', title: 'Wash hands');
      expect(motionClipsForStep(step).map((clip) => clip.name).toList(), [
        'hands_wash',
      ]);
    },
  );

  test('applying makeup does not start a makeup removal sequence', () {
    final step = CareStep(id: 'makeup', title: 'Apply makeup');
    expect(motionClipsForStep(step), isEmpty);
  });
}
