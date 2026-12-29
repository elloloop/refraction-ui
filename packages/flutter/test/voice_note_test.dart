import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

Widget app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool still = false,
  double width = 320,
  double scale = 1,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.minimalLight(),
    child: MediaQuery(
      data: MediaQueryData(
        disableAnimations: still,
        textScaler: TextScaler.linear(scale),
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Center(
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  late List<String> calls;
  late List<Duration> seeks;
  setUp(() {
    calls = [];
    seeks = [];
  });

  RefractionVoiceNote note({
    RefractionVoiceNoteStatus status = RefractionVoiceNoteStatus.paused,
    Duration position = const Duration(seconds: 12),
    Duration? duration = const Duration(seconds: 40),
    double? playbackRate,
    double initialPlaybackRate = 1,
    List<double> playbackRates = const [1, 1.5, 2],
    ValueChanged<double>? onPlaybackRateChanged,
  }) => RefractionVoiceNote(
    samples: const [0.2, 0.8, 0.4],
    status: status,
    position: position,
    duration: duration,
    playbackRate: playbackRate,
    initialPlaybackRate: initialPlaybackRate,
    playbackRates: playbackRates,
    onPlaybackRateChanged: onPlaybackRateChanged,
    onPlay: () => calls.add('play'),
    onPause: () => calls.add('pause'),
    onSeek: seeks.add,
  );

  Finder wave() => find.byType(RefractionWaveform).first;

  testWidgets('plays, pauses and shows the time', (tester) async {
    await tester.pumpWidget(app(note()));
    expect(find.text('0:12 / 0:40'), findsOneWidget);
    await tester.tap(findLineIcon(RefractionIcons.voicePlay));
    await tester.pumpWidget(
      app(note(status: RefractionVoiceNoteStatus.playing)),
    );
    await tester.tap(findLineIcon(RefractionIcons.voicePause));
    await tester.pumpWidget(app(note(status: RefractionVoiceNoteStatus.ended)));
    await tester.tap(findLineIcon(RefractionIcons.voicePlay));
    expect(calls, ['play', 'pause', 'play']);
  });

  testWidgets('seeks to a press and along a drag, within the note', (
    tester,
  ) async {
    await tester.pumpWidget(app(note()));
    final box = tester.getRect(wave());

    await tester.tapAt(Offset(box.left + box.width / 4, box.center.dy));
    expect(seeks.single.inSeconds, 10);

    seeks.clear();
    await tester.dragFrom(box.center, Offset(box.width, 0));
    expect(seeks.last, const Duration(seconds: 40));
  });

  testWidgets('seeks with the keys', (tester) async {
    await tester.pumpWidget(app(note()));
    // Play, then the waveform.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.home,
      LogicalKeyboardKey.end,
      LogicalKeyboardKey.keyA,
    ]) {
      await tester.sendKeyEvent(key);
    }
    expect(seeks.map((s) => s.inSeconds), [17, 17, 7, 7, 0, 40]);
  });

  testWidgets('leaves a key with a modifier to the browser', (tester) async {
    await tester.pumpWidget(app(note()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    expect(seeks, isEmpty);
  });

  testWidgets('stands the middle of the playhead on the place', (tester) async {
    await tester.pumpWidget(app(note()));
    final box = tester.getRect(wave());
    final head = find.descendant(
      of: find.ancestor(of: wave(), matching: find.byType(Stack)).first,
      matching: find.byType(Positioned),
    );
    // 12 of 40 seconds.
    expect(
      tester.getCenter(head).dx,
      moreOrLessEquals(box.left + box.width * 0.3, epsilon: 0.01),
    );
  });

  testWidgets('runs time the way the text does', (tester) async {
    await tester.pumpWidget(app(note(), direction: TextDirection.rtl));
    final box = tester.getRect(wave());
    await tester.tapAt(Offset(box.left + box.width / 4, box.center.dy));
    expect(seeks.single.inSeconds, 30);

    seeks.clear();
    // The press gave the waveform the focus.
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(seeks.map((s) => s.inSeconds).toSet(), {17, 7});
  });

  testWidgets('is a slider to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(note()));

    final slider = find.semantics.byLabel('Seek');
    expect(slider, findsOne);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Seek')),
      isSemantics(
        isSlider: true,
        value: '0:12 of 0:40',
        increasedValue: '0:17 of 0:40',
        decreasedValue: '0:07 of 0:40',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    tester.semantics.increase(slider);
    tester.semantics.decrease(slider);
    expect(seeks.map((s) => s.inSeconds), [17, 7]);
    expect(find.bySemanticsLabel('Voice note'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('cannot seek without a length, but still shows the time', (
    tester,
  ) async {
    await tester.pumpWidget(app(note(duration: null)));
    expect(find.text('0:12 / 0:00'), findsOneWidget);
    await tester.tap(wave());
    expect(seeks, isEmpty);
  });

  testWidgets('steps through the speeds', (tester) async {
    final handle = tester.ensureSemantics();
    final rates = <double>[];
    await tester.pumpWidget(app(note(onPlaybackRateChanged: rates.add)));

    for (final label in ['1×', '1.5×', '2×']) {
      await tester.tap(find.text(label));
      await tester.pump();
    }
    expect(rates, [1.5, 2, 1]);

    tester.semantics.tap(find.semantics.byLabel('Playback speed 1×'));
    expect(rates.last, 1.5);

    // The app's own speed, not in the list, starts the list again.
    await tester.pumpWidget(
      app(note(playbackRate: 3, onPlaybackRateChanged: rates.add)),
    );
    await tester.tap(find.text('3×'));
    expect(rates.last, 1);

    await tester.pumpWidget(
      app(
        note(
          playbackRate: -1,
          playbackRates: const [],
          onPlaybackRateChanged: rates.add,
        ),
      ),
    );
    await tester.tap(find.text('1×'));
    expect(rates.last, 1);
    handle.dispose();
  });

  testWidgets('starts at its own speed', (tester) async {
    await tester.pumpWidget(app(note(initialPlaybackRate: 1.5)));
    await tester.tap(find.text('1.5×'));
    await tester.pump();
    expect(find.text('2×'), findsOneWidget);
  });

  testWidgets('the former names of the speed still work', (tester) async {
    final rates = <double>[];
    final old = RefractionVoiceNote(
      samples: const [1],
      onPlay: () {},
      onPause: () {},
      onSeek: (_) {},
      // ignore: deprecated_member_use_from_same_package
      rate: 1,
      // ignore: deprecated_member_use_from_same_package
      rates: const [1, 3],
      // ignore: deprecated_member_use_from_same_package
      onRateChanged: rates.add,
    );
    await tester.pumpWidget(app(old));
    await tester.tap(find.text('1×'));
    expect(rates, [3]);
    // ignore: deprecated_member_use_from_same_package
    expect((old.rate, old.rates), (1, const [1.0, 3.0]));
  });

  testWidgets('says that it is loading', (tester) async {
    await tester.pumpWidget(
      app(note(status: RefractionVoiceNoteStatus.loading)),
    );
    expect(find.text('Loading…'), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(
      app(note(status: RefractionVoiceNoteStatus.loading), still: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Loading…'), findsOneWidget);
  });

  testWidgets('stops everything when the audio fails', (tester) async {
    await tester.pumpWidget(app(note(status: RefractionVoiceNoteStatus.error)));
    expect(find.text('This voice note could not be played'), findsOneWidget);

    await tester.tap(find.byType(RefractionIconButton));
    await tester.tap(find.text('1×'));
    await tester.tap(wave());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    expect(calls, isEmpty);
    expect(seeks, isEmpty);
  });

  testWidgets('is still a slider, turned off, when the audio fails', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(note(status: RefractionVoiceNoteStatus.error)));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Seek')),
      isSemantics(isSlider: true, hasEnabledState: true, isEnabled: false),
    );
    tester.semantics.increase(find.semantics.byLabel('Seek'));
    expect(seeks, isEmpty);
    handle.dispose();
  });

  testWidgets('keeps the loading ring still for less motion', (tester) async {
    await tester.pumpWidget(
      app(note(status: RefractionVoiceNoteStatus.loading), still: true),
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Loading…'), findsOneWidget);
  });

  testWidgets('wraps long error words at large text on a narrow card', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        note(status: RefractionVoiceNoteStatus.error),
        width: 280,
        scale: 2,
        direction: TextDirection.rtl,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('marks no place in a note that cannot be played', (tester) async {
    Finder playhead() => find.descendant(
      of: find.ancestor(of: wave().first, matching: find.byType(Stack)).first,
      matching: find.byType(Positioned),
    );
    await tester.pumpWidget(app(note()));
    expect(playhead(), findsOneWidget);

    await tester.pumpWidget(app(note(status: RefractionVoiceNoteStatus.error)));
    expect(playhead(), findsNothing);
  });

  testWidgets('outlines a note that cannot be played in a soft red', (
    tester,
  ) async {
    await tester.pumpWidget(app(note(status: RefractionVoiceNoteStatus.error)));
    final colors = RefractionThemeData.minimalLight().colors;
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(RefractionVoiceNote),
            matching: find.byType(Container),
          )
          .first,
    );
    expect(
      ((box.decoration! as BoxDecoration).border! as Border).top.color,
      colors.destructiveText.withValues(alpha: 0.5),
    );
    expect(
      tester
          .widget<RefractionIcon>(findLineIcon(RefractionIcons.voiceError))
          .size,
      12,
    );
  });

  testWidgets('writes the times from left to right in every language', (
    tester,
  ) async {
    await tester.pumpWidget(app(note(), direction: TextDirection.rtl));
    for (final text in ['0:12 / 0:40', '1×']) {
      expect(
        tester.widget<Text>(find.text(text)).textDirection,
        TextDirection.ltr,
      );
    }
  });

  testWidgets('fits large text in a narrow space', (tester) async {
    await tester.pumpWidget(
      app(
        note(status: RefractionVoiceNoteStatus.error),
        width: 220,
        scale: 3,
        direction: TextDirection.rtl,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  expectReadableInEveryTheme(
    'a voice note in every status',
    () => Column(
      spacing: 12,
      children: [
        for (final status in RefractionVoiceNoteStatus.values)
          note(status: status),
      ],
    ),
  );

  testWidgets('draws a silent moment as a dot', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionVoiceNote(
          samples: const [0, double.nan, -0.5, 2],
          onPlay: () {},
          onPause: () {},
          onSeek: (_) {},
        ),
      ),
    );
    expect(tester.widget<RefractionWaveform>(wave()).samples, [
      0.2,
      0.2,
      0.5,
      2,
    ]);
  });

  testWidgets('draws a row of dots when there are no samples', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionVoiceNote(
          samples: const [],
          onPlay: () {},
          onPause: () {},
          onSeek: (_) {},
        ),
      ),
    );
    expect(tester.widget<RefractionWaveform>(wave()).samples, [0.1]);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [
        RefractionVoiceNoteStyle(playedColor: themed, unplayedColor: themed),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(
            body: RefractionVoiceNote(
              samples: const [1],
              duration: const Duration(seconds: 4),
              onPlay: () {},
              onPause: () {},
              onSeek: (_) {},
              style: const RefractionVoiceNoteStyle(
                playedColor: own,
                speedColor: own,
              ),
            ),
          ),
        ),
      ),
    );
    final waves = tester.widgetList<RefractionWaveform>(
      find.byType(RefractionWaveform),
    );
    expect([for (final wave in waves) wave.color], [themed, own]);
    expect(
      tester.widget<Text>(find.text('0:00 / 0:04')).style!.color,
      data.colors.mutedForeground,
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('1×'))).style.color,
      own,
    );
  });

  testWidgets('the speed takes the color of the text on the surface', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    await tester.pumpWidget(
      app(
        RefractionVoiceNote(
          samples: const [1],
          onPlay: () {},
          onPause: () {},
          onSeek: (_) {},
          style: const RefractionVoiceNoteStyle(foreground: own),
        ),
      ),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('1×'))).style.color,
      own,
    );
  });

  testWidgets('seeks at the press, with no ring round a pressed track', (
    tester,
  ) async {
    await tester.pumpWidget(app(note()));
    final box = tester.getRect(wave());
    final press = await tester.startGesture(
      Offset(box.left + box.width / 2, box.center.dy),
    );
    expect(seeks.single.inSeconds, 20);
    await press.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('has one size of play button and no tooltips on a note', (
    tester,
  ) async {
    await tester.pumpWidget(app(note()));
    expect(
      tester.getSize(find.byType(RefractionIconButton)),
      const Size.square(40),
    );
    expect(find.byType(RefractionTooltip), findsNothing);
  });
}
