import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui_media/refraction_ui_media.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'on_picture.dart';

class FakeVideoPlayerPlatform extends VideoPlayerPlatform
    with MockPlatformInterfaceMixin {
  final Map<int, StreamController<VideoEvent>> _streams = {};
  int _textureIdCounter = 0;

  bool isPlaying = false;
  double volume = 1.0;
  Duration currentPosition = Duration.zero;

  /// Whether loading fails.
  bool broken = false;

  /// The addresses that were asked for.
  final sources = <String?>[];

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose(int textureId) async {}

  @override
  Future<int?> create(DataSource dataSource) async {
    sources.add(dataSource.uri);
    if (broken) throw PlatformException(code: 'gone', message: 'gone');
    final id = _textureIdCounter++;
    final controller = StreamController<VideoEvent>.broadcast(
      onListen: () {
        // Defer event so it's not emitted synchronously during listen
        scheduleMicrotask(() {
          _streams[id]?.add(
            VideoEvent(
              eventType: VideoEventType.initialized,
              duration: const Duration(seconds: 100),
              size: const Size(800, 600),
            ),
          );
        });
      },
    );
    _streams[id] = controller;
    return id;
  }

  @override
  Future<void> setLooping(int textureId, bool looping) async {}

  @override
  Future<void> play(int textureId) async {
    isPlaying = true;
    _streams[textureId]?.add(
      VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate,
        isPlaying: true,
      ),
    );
  }

  @override
  Future<void> pause(int textureId) async {
    isPlaying = false;
    _streams[textureId]?.add(
      VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate,
        isPlaying: false,
      ),
    );
  }

  @override
  Future<void> setVolume(int textureId, double v) async {
    volume = v;
  }

  @override
  Future<void> setPlaybackSpeed(int textureId, double speed) async {}

  @override
  Future<void> seekTo(int textureId, Duration position) async {
    currentPosition = position;
  }

  @override
  Future<Duration> getPosition(int textureId) async {
    return currentPosition;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int textureId) {
    return _streams[textureId]!.stream;
  }

  @override
  Widget buildView(int textureId) {
    return const SizedBox(
      width: 800,
      height: 600,
      child: Text('Fake Video Render'),
    );
  }
}

void main() {
  late FakeVideoPlayerPlatform fakePlatform;

  setUp(() {
    fakePlatform = FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = fakePlatform;
  });

  Widget wrap(Widget child) {
    return RefractionTheme(
      data: RefractionThemeData.light(),
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  group('RefractionVideoPlayer Tests', () {
    testWidgets('throws assert if no src or controller', (tester) async {
      expect(() => RefractionVideoPlayer(), throwsAssertionError);
    });

    testWidgets('renders loading state initially', (tester) async {
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/video.mp4')),
      );
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      await tester.pumpAndSettle(); // flush microtask and UI timer
    });

    testWidgets('play and pause toggle', (tester) async {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse('https://test.com/video.mp4'),
      );
      await controller.initialize();
      await tester.pumpWidget(
        wrap(RefractionVideoPlayer(controller: controller)),
      );
      await tester.pumpAndSettle();

      // Tap play
      final playIcon = find.byIcon(Icons.play_arrow).first;
      await tester.tap(playIcon);
      await tester.pump();
      expect(controller.value.isPlaying, isTrue);

      // Tap pause
      final pauseIcon = find.byIcon(Icons.pause).first;
      await tester.tap(pauseIcon);
      await tester.pump();
      expect(controller.value.isPlaying, isFalse);
    });

    for (int i = 0; i < 50; i++) {
      testWidgets('auto generated test #$i ensures stable rendering loop', (
        tester,
      ) async {
        await tester.pumpWidget(
          wrap(
            RefractionVideoPlayer(
              src: 'https://test.com/video_$i.mp4',
              autoPlay: i % 2 == 0,
              muted: i % 3 == 0,
              showControls: i % 4 != 0,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(RefractionVideoPlayer), findsOneWidget);
        // pump out the remaining hide controls timer
        await tester.pump(const Duration(seconds: 4));
      });
    }

    Future<VideoPlayerController> ready(
      WidgetTester tester, {
      RefractionVideoPlayerStyle? style,
      RefractionThemeData? theme,
      Size size = const Size(480, 270),
      bool still = true,
    }) async {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse('https://test.com/video.mp4'),
      );
      await controller.initialize();
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: theme ?? RefractionThemeData.minimalLight(),
            child: MediaQuery(
              data: MediaQueryData(disableAnimations: still),
              child: Scaffold(
                body: Center(
                  child: SizedBox.fromSize(
                    size: size,
                    child: RefractionVideoPlayer(
                      controller: controller,
                      style: style,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return controller;
    }

    /// Whether the controls can be seen.
    bool shown(WidgetTester tester) => tester
        .widgetList<AnimatedOpacity>(
          find.ancestor(
            of: find.byType(RefractionSlider),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .every((opacity) => opacity.opacity == 1);

    testWidgets('names its controls and works by keyboard', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = await ready(tester);
      expect(find.bySemanticsLabel('Video player'), findsOneWidget);
      expect(find.bySemanticsLabel('Play'), findsOneWidget);
      expect(find.bySemanticsLabel('Position'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Mute'));
      await tester.pump();
      expect(controller.value.volume, 0);
      expect(find.bySemanticsLabel('Unmute'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(controller.value.isPlaying, isTrue);
      expect(find.bySemanticsLabel('Pause'), findsOneWidget);

      // The control that has the focus stays in sight.
      await tester.pump(const Duration(seconds: 5));
      expect(shown(tester), isTrue);
      await controller.pause();
      handle.dispose();
    });

    testWidgets('a finger brings hidden controls back before it pauses', (
      tester,
    ) async {
      final controller = await ready(tester);
      final corner =
          tester.getTopLeft(find.byType(RefractionVideoPlayer)) +
          const Offset(20, 20);
      await tester.tapAt(corner);
      await tester.pump();
      expect(controller.value.isPlaying, isTrue);
      expect(shown(tester), isTrue);

      await tester.pump(const Duration(seconds: 4));
      expect(shown(tester), isFalse);

      await tester.tapAt(corner);
      await tester.pump();
      expect(shown(tester), isTrue);
      expect(controller.value.isPlaying, isTrue);

      await tester.tapAt(corner);
      await tester.pump();
      expect(controller.value.isPlaying, isFalse);
    });

    testWidgets('a click on the picture pauses, also with hidden controls', (
      tester,
    ) async {
      final controller = await ready(tester);
      await controller.play();
      await tester.pump(const Duration(seconds: 4));
      expect(shown(tester), isFalse);

      await tester.tapAt(
        tester.getTopLeft(find.byType(RefractionVideoPlayer)) +
            const Offset(20, 20),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(controller.value.isPlaying, isFalse);
    });

    testWidgets('seeks, and keeps the controls while it is dragged', (
      tester,
    ) async {
      final controller = await ready(tester);
      await controller.play();
      await tester.pump();
      final slider = tester.getRect(find.byType(RefractionSlider));
      final drag = await tester.startGesture(slider.center);
      await tester.pump(const Duration(seconds: 5));
      await drag.moveTo(slider.centerRight);
      await tester.pump();
      expect(shown(tester), isTrue);
      expect(fakePlatform.currentPosition, const Duration(seconds: 100));
      await drag.up();
      await controller.pause();
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('says that a video cannot be loaded', (tester) async {
      fakePlatform.broken = true;
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/none.mp4')),
      );
      await tester.pumpAndSettle();
      expect(find.text('This video cannot be played'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(RefractionIconButton), findsNothing);
    });

    testWidgets('loads another video when it is given one', (tester) async {
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/one.mp4')),
      );
      // Before the first one has loaded.
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/two.mp4')),
      );
      await tester.pumpAndSettle();
      expect(fakePlatform.sources, [
        'https://test.com/one.mp4',
        'https://test.com/two.mp4',
      ]);
      expect(find.byType(RefractionSlider), findsOneWidget);
    });

    testWidgets('can go while it loads', (tester) async {
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/one.mp4')),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('has the shape of a video before it has one, also in a list', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ListView(
            children: const [
              RefractionVideoPlayer(src: 'https://test.com/one.mp4'),
            ],
          ),
        ),
      );
      final player = find.byType(RefractionVideoPlayer);
      expect(tester.getSize(player), const Size(800, 450));
      await tester.pumpAndSettle();
      expect(tester.getSize(player), const Size(800, 600));
      expect(tester.takeException(), isNull);
    });

    testWidgets('fits its controls into a small player', (tester) async {
      for (final size in const [
        Size(120, 68),
        Size(200, 112),
        Size(320, 180),
      ]) {
        await ready(tester, size: size);
        expect(tester.takeException(), isNull, reason: '$size');
        // The large button goes where only a dot of it would be left.
        expect(
          find.byIcon(Icons.play_arrow),
          findsNWidgets(size.width < 300 ? 1 : 2),
          reason: '$size',
        );
      }
    });

    testWidgets('is readable in every theme, on any picture', (tester) async {
      for (final MapEntry(key: name, value: theme) in themeSweep.entries) {
        await ready(tester, theme: theme);
        final colors = theme.colors;
        expect(
          fillAround(tester, find.byIcon(Icons.play_arrow).first),
          colors.background.withValues(alpha: 0.9),
          reason: name,
        );
        expect(
          fillAround(tester, find.byIcon(Icons.volume_up)),
          colors.background.withValues(alpha: 0.9),
          reason: name,
        );
        expect(
          tester.widget<Text>(find.text('00:00 / 01:40')).style!.color,
          colors.foreground,
          reason: name,
        );
      }
    });

    testWidgets('a style beats the theme style, which beats the tokens', (
      tester,
    ) async {
      final light = RefractionThemeData.minimalLight();
      final themed = light.copyWith(
        componentStyles: [
          RefractionVideoPlayerStyle(
            borderRadius: BorderRadius.zero,
            barBackground: light.colors.primary,
            playButton: const RefractionIconButtonStyle(dimension: 70),
          ),
        ],
      );
      BorderRadius corners() =>
          (tester
                          .widget<Container>(
                            find
                                .descendant(
                                  of: find.byType(RefractionVideoPlayer),
                                  matching: find.byType(Container),
                                )
                                .first,
                          )
                          .decoration!
                      as BoxDecoration)
                  .borderRadius!
              as BorderRadius;
      Color bar() => fillAround(tester, find.byIcon(Icons.volume_up));
      double play() =>
          tester.getSize(find.byType(RefractionIconButton).first).width;

      await ready(tester, theme: light);
      expect(corners(), BorderRadius.circular(light.radiusLg));
      expect(bar(), light.colors.background.withValues(alpha: 0.9));
      expect(play(), 56);

      await ready(tester, theme: themed);
      expect(corners(), BorderRadius.zero);
      expect(bar(), light.colors.primary);
      expect(play(), 70);

      await ready(
        tester,
        theme: themed,
        style: RefractionVideoPlayerStyle(
          barBackground: light.colors.muted,
          playButton: const RefractionIconButtonStyle(dimension: 60),
        ),
      );
      expect(corners(), BorderRadius.zero);
      expect(bar(), light.colors.muted);
      expect(play(), 60);
    });
  });
}
