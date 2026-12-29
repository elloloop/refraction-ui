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

import 'line_icon_find.dart';

class FakeVideoPlayerPlatform extends VideoPlayerPlatform
    with MockPlatformInterfaceMixin {
  final Map<int, StreamController<VideoEvent>> _streams = {};
  int _textureIdCounter = 0;

  bool isPlaying = false;
  double volume = 1.0;
  Duration currentPosition = Duration.zero;

  /// Whether loading fails.
  bool broken = false;

  /// How long each video is.
  Duration length = const Duration(seconds: 100);

  /// Says that the last video waits for more of itself, or goes on.
  void wait(bool waits) => _streams[_textureIdCounter - 1]!.add(
    VideoEvent(
      eventType: waits
          ? VideoEventType.bufferingStart
          : VideoEventType.bufferingEnd,
    ),
  );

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
              duration: length,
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
    testWidgets('holds the place of a video that is still to come', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(wrap(const RefractionVideoPlayer()));
      expect(find.text('Coming soon'), findsOneWidget);
      expect(find.bySemanticsLabel('Video player'), findsOneWidget);
      expect(find.byType(RefractionIconButton), findsNothing);
      expect(find.byType(RefractionSpinner), findsNothing);

      await tester.pumpWidget(
        wrap(
          const RefractionVideoPlayer(
            labels: RefractionVideoPlayerLabels(empty: 'Folgt bald'),
          ),
        ),
      );
      expect(find.text('Folgt bald'), findsOneWidget);

      // It gives way to the video.
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/video.mp4')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Coming soon'), findsNothing);
      expect(find.byType(RefractionSlider), findsOneWidget);
      handle.dispose();
    });

    testWidgets('renders loading state initially', (tester) async {
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/video.mp4')),
      );
      expect(find.byType(RefractionSpinner), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      await tester.pumpAndSettle(); // flush microtask and UI timer
      expect(find.byType(RefractionSpinner), findsNothing);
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
      final playIcon = findLineIcon(RefractionIcons.play).first;
      await tester.tap(playIcon);
      await tester.pump();
      expect(controller.value.isPlaying, isTrue);

      // Tap pause
      final pauseIcon = findLineIcon(RefractionIcons.pause).first;
      await tester.tap(pauseIcon);
      await tester.pump();
      expect(controller.value.isPlaying, isFalse);
    });

    testWidgets('its middle mark is half of what is inside the edge', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/video.mp4')),
      );
      await tester.pumpAndSettle();
      // A button of 56 with an edge of 1 on each side.
      expect(
        tester.getSize(
          find.descendant(
            of: findLineIcon(RefractionIcons.play).first,
            matching: find.byType(CustomPaint),
          ),
        ),
        const Size.square(27),
      );
      await tester.pump(const Duration(seconds: 4));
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
              controls: i % 4 != 0,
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
      TextDirection direction = TextDirection.ltr,
      RefractionVideoPlayerLabels labels = const RefractionVideoPlayerLabels(),
      ValueChanged<RefractionVideoState>? onStateChanged,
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
                    child: Directionality(
                      textDirection: direction,
                      child: RefractionVideoPlayer(
                        controller: controller,
                        style: style,
                        labels: labels,
                        onStateChanged: onStateChanged,
                      ),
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

    testWidgets('its middle button grows under the pointer', (tester) async {
      await ready(tester);
      double scale() => tester
          .widget<AnimatedScale>(
            find
                .ancestor(
                  of: findLineIcon(RefractionIcons.play).first,
                  matching: find.byType(AnimatedScale),
                )
                .first,
          )
          .scale;
      expect(scale(), 1);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(findLineIcon(RefractionIcons.play).first),
      );
      await tester.pump();
      expect(scale(), 1.05);
    });

    testWidgets('is a region to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await ready(tester);
      expect(find.bySemanticsLabel('Video player'), findsOneWidget);
      handle.dispose();
    });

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
      expect(find.byType(RefractionSpinner), findsNothing);
      expect(find.byType(RefractionIconButton), findsNothing);
    });

    testWidgets('tells a screen reader and the app about it, too', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final states = <RefractionVideoState>[];
      fakePlatform.broken = true;
      await tester.pumpWidget(
        wrap(
          RefractionVideoPlayer(
            src: 'https://test.com/none.mp4',
            onStateChanged: states.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(states.last, RefractionVideoState.error);
      expect(
        tester.getSemantics(find.text('This video cannot be played')),
        // An alert, which is read out as soon as it is there.
        isSemantics(label: 'This video cannot be played'),
      );
      handle.dispose();
    });

    testWidgets('tells the app each new state, also one that builds again', (
      tester,
    ) async {
      final states = <RefractionVideoState>[];
      final controller = VideoPlayerController.networkUrl(
        Uri.parse('https://test.com/video.mp4'),
      );
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) => RefractionVideoPlayer(
              controller: controller,
              onStateChanged: (state) => setState(() => states.add(state)),
            ),
          ),
        ),
      );
      await tester.pump();
      // The first load is no news: nothing has been asked to play.
      expect(states, isEmpty);
      expect(tester.takeException(), isNull);

      await controller.initialize();
      // Loading ends with the platform's word that it does not play yet.
      await tester.pump();
      await controller.play();
      await tester.pump();
      await controller.pause();
      await tester.pump();
      expect(states, [
        RefractionVideoState.idle,
        RefractionVideoState.playing,
        RefractionVideoState.paused,
      ]);
    });

    testWidgets('turns a ring while it waits for more, and can be stopped', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final controller = await ready(tester);
      await controller.play();
      await tester.pump(const Duration(seconds: 4));
      // One pump hands the event over, the next one draws it.
      fakePlatform.wait(true);
      await tester.pump();
      await tester.pump();
      expect(find.byType(RefractionSpinner), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.bySemanticsLabel('Pause'), findsOneWidget);
      expect(shown(tester), isTrue);

      fakePlatform.wait(false);
      await tester.pump();
      await tester.pump();
      expect(find.byType(RefractionSpinner), findsNothing);
      await controller.pause();
      handle.dispose();
    });

    testWidgets('is as wide as its size, and gives way', (tester) async {
      Future<Size> sizeOf(
        RefractionVideoPlayerSize size, {
        double width = 1000,
      }) async {
        tester.view
          ..physicalSize = Size(width, 1000)
          ..devicePixelRatio = 1;
        await tester.pumpWidget(
          // A list gives its children all of its width.
          wrap(ListView(children: [RefractionVideoPlayer(size: size)])),
        );
        return tester.getSize(find.byType(AspectRatio));
      }

      addTearDown(tester.view.reset);
      const sizes = RefractionVideoPlayerSize.values;
      expect(await sizeOf(sizes[0]), const Size(384, 216));
      expect(await sizeOf(sizes[1]), const Size(672, 378));
      expect(await sizeOf(sizes[2]), const Size(896, 504));
      expect(await sizeOf(sizes[3]), const Size(1000, 562.5));
      expect(await sizeOf(sizes[1], width: 320), const Size(320, 180));
    });

    testWidgets('the arrow keys move by five seconds, the way they point', (
      tester,
    ) async {
      Future<void> focusSlider() async {
        // Play, sound, slider.
        for (var i = 0; i < 3; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pump();
      }

      var controller = await ready(tester);
      await focusSlider();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(controller.value.position, const Duration(seconds: 5));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(controller.value.position, const Duration(seconds: 10));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(controller.value.position, Duration.zero);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      expect(controller.value.position, const Duration(seconds: 100));

      await tester.pumpWidget(const SizedBox());
      fakePlatform.currentPosition = Duration.zero;
      controller = await ready(tester, direction: TextDirection.rtl);
      await focusSlider();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(controller.value.position, const Duration(seconds: 5));
    });

    testWidgets('says the time in words', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = await ready(tester);
      await controller.seekTo(const Duration(seconds: 12));
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Position')),
        isSemantics(isSlider: true, value: '0:12 of 1:40'),
      );

      await ready(
        tester,
        labels: RefractionVideoPlayerLabels(
          time: (position, duration) => '$position von $duration',
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Position')),
        isSemantics(value: '0:00 von 1:40'),
      );
      handle.dispose();
    });

    testWidgets('writes the time as m:ss, and with hours when it is long', (
      tester,
    ) async {
      await ready(tester);
      expect(find.text('0:00 / 1:40'), findsOneWidget);
      fakePlatform.length = const Duration(hours: 1, minutes: 2, seconds: 5);
      await ready(tester);
      expect(find.text('0:00 / 1:02:05'), findsOneWidget);
    });

    testWidgets('has only the time so far of a video without an end', (
      tester,
    ) async {
      fakePlatform.length = Duration.zero;
      await ready(tester);
      expect(find.text('0:00'), findsOneWidget);
      expect(
        tester
            .widget<RefractionSlider>(find.byType(RefractionSlider))
            .onChanged,
        isNull,
      );
    });

    testWidgets('turns the sound on as loud as it was', (tester) async {
      final controller = await ready(tester);
      await controller.setVolume(0.4);
      await tester.pump();
      await tester.tap(findLineIcon(RefractionIcons.sound));
      await tester.pump();
      expect(controller.value.volume, 0);
      await tester.tap(findLineIcon(RefractionIcons.soundOff));
      await tester.pump();
      expect(controller.value.volume, 0.4);
    });

    testWidgets('shows the poster until the video first plays', (tester) async {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse('https://test.com/video.mp4'),
      );
      await controller.initialize();
      await tester.pumpWidget(
        wrap(
          RefractionVideoPlayer(
            controller: controller,
            poster: 'https://test.com/poster.jpg',
          ),
        ),
      );
      expect(find.byType(Image), findsOneWidget);
      await controller.play();
      await tester.pump();
      expect(find.byType(Image), findsNothing);
      // Nor again while it waits.
      fakePlatform.wait(true);
      await tester.pump();
      expect(find.byType(Image), findsNothing);
      fakePlatform.wait(false);
      await controller.pause();
      await tester.pump();
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('hides the controls as soon as the mouse leaves', (
      tester,
    ) async {
      final controller = await ready(tester);
      await controller.play();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(RefractionVideoPlayer)));
      await tester.pump();
      expect(shown(tester), isTrue);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(shown(tester), isFalse);
      await controller.pause();
    });

    testWidgets('the old names still work', (tester) async {
      const words = TextStyle(fontSize: 20);
      const player = RefractionVideoPlayer(
        // ignore: deprecated_member_use_from_same_package
        showControls: false,
        // ignore: deprecated_member_use_from_same_package
        style: RefractionVideoPlayerStyle(errorStyle: words),
      );
      expect(player.controls, isFalse);
      expect(player.style!.emptyStyle, words);
      await tester.pumpWidget(wrap(player));
      expect(tester.widget<Text>(find.text('Coming soon')).style!.fontSize, 20);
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
      // The box stays, with a video of another shape inside it.
      expect(tester.getSize(player), const Size(800, 450));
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
          findLineIcon(RefractionIcons.play),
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
          fillAround(tester, findLineIcon(RefractionIcons.play).first),
          colors.background.withValues(alpha: 0.9),
          reason: name,
        );
        expect(
          fillAround(tester, findLineIcon(RefractionIcons.sound)),
          colors.background.withValues(alpha: 0.9),
          reason: name,
        );
        expect(
          tester.widget<Text>(find.text('0:00 / 1:40')).style!.color,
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
      Color bar() => fillAround(tester, findLineIcon(RefractionIcons.sound));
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

    testWidgets('the bar has the height, the edge and the place of the style', (
      tester,
    ) async {
      await ready(
        tester,
        style: const RefractionVideoPlayerStyle(
          barHeight: 56,
          barBorderWidth: 3,
          barMargin: EdgeInsets.fromLTRB(20, 0, 20, 12),
          duration: Duration(seconds: 1),
        ),
        still: false,
      );
      final bar = find
          .ancestor(
            of: findLineIcon(RefractionIcons.sound),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.decoration is BoxDecoration &&
                  (widget.decoration! as BoxDecoration).border != null,
            ),
          )
          .last;
      final player = tester.getRect(find.byType(RefractionVideoPlayer));
      expect(
        tester.getRect(bar),
        Rect.fromLTRB(
          player.left + 20,
          player.bottom - 68,
          player.right - 20,
          player.bottom - 12,
        ),
      );
      final decoration =
          tester.widget<Container>(bar).decoration! as BoxDecoration;
      expect((decoration.border! as Border).top.width, 3);
      expect(
        tester
            .widget<AnimatedOpacity>(
              find.ancestor(of: bar, matching: find.byType(AnimatedOpacity)),
            )
            .duration,
        const Duration(seconds: 1),
      );
    });
  });
  group('a player as a page sees it', () {
    testWidgets('takes an empty address for no video', (tester) async {
      await tester.pumpWidget(wrap(const RefractionVideoPlayer(src: '')));
      expect(find.text('Coming soon'), findsOneWidget);
      expect(fakePlatform.sources, isEmpty);
    });

    testWidgets('stays muted when it is given another video', (tester) async {
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/a.mp4')),
      );
      await tester.pumpAndSettle();
      await tester.tap(findLineIcon(RefractionIcons.sound).first);
      await tester.pump();
      expect(fakePlatform.volume, 0);
      await tester.pumpWidget(
        wrap(const RefractionVideoPlayer(src: 'https://test.com/b.mp4')),
      );
      await tester.pumpAndSettle();
      expect(fakePlatform.volume, 0);
    });

    testWidgets('does not tell of loading before it is first played', (
      tester,
    ) async {
      final states = <Object?>[];
      await tester.pumpWidget(
        wrap(
          RefractionVideoPlayer(
            src: 'https://test.com/a.mp4',
            onStateChanged: states.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect('$states', isNot(contains('loading')));
    });
  });
}
