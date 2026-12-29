import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  final finder = find.byType(RefractionSlider);

  /// What the slider paints with.
  SliderThemeData theme(WidgetTester tester) =>
      SliderTheme.of(tester.element(find.byType(Slider)));

  expectReadableInEveryTheme(
    'a slider beside its label',
    () => Column(
      children: [
        for (final value in [0.0, 40.0, 100.0])
          Row(
            children: [
              const Text('Volume'),
              Expanded(
                child: RefractionSlider(value: value, onChanged: (_) {}),
              ),
            ],
          ),
      ],
    ),
  );

  testWidgets('the track runs from edge to edge, the thumb stays inside', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    for (final (direction, value, middle) in [
      (TextDirection.ltr, 0.0, 9.0),
      (TextDirection.ltr, 50.0, 100.0),
      (TextDirection.ltr, 100.0, 191.0),
      (TextDirection.rtl, 0.0, 191.0),
    ]) {
      await tester.pumpWidget(
        themed(
          RefractionSlider(value: value, onChanged: (_) {}),
          width: 200,
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      final centre = tester.getSize(finder).height / 2;
      final (start, end) = direction == TextDirection.ltr
          ? (0.0, middle)
          : (middle, 200.0);
      const pill = Radius.circular(999);
      expect(
        find.byType(Slider),
        paints
          ..rrect(
            rrect: RRect.fromRectAndRadius(
              Rect.fromLTWH(0, centre - 3, 200, 6),
              pill,
            ),
            color: colors.mutedForeground.withValues(alpha: 0.25),
          )
          ..rrect(
            rrect: RRect.fromLTRBAndCorners(
              start,
              centre - 3,
              end,
              centre + 3,
              topLeft: direction == TextDirection.ltr ? pill : Radius.zero,
              bottomLeft: direction == TextDirection.ltr ? pill : Radius.zero,
              topRight: direction == TextDirection.rtl ? pill : Radius.zero,
              bottomRight: direction == TextDirection.rtl ? pill : Radius.zero,
            ),
            color: colors.primary,
          ),
        reason: '$direction, $value',
      );
    }
  });

  testWidgets('a drag and the arrow keys move it', (tester) async {
    var value = 0.0;
    await tester.pumpWidget(
      themed(
        StatefulBuilder(
          builder: (context, setState) => RefractionSlider(
            value: value,
            onChanged: (next) => setState(() => value = next),
          ),
        ),
        width: 218,
      ),
    );
    final at = tester.getTopLeft(finder);
    // The thumb can go from 9 to 209.
    await tester.tapAt(at + const Offset(109, 20));
    await tester.pumpAndSettle();
    expect(value, 50);

    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(value, 51);
  });

  testWidgets('shows a ring only for the focus of the keyboard', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(
      themed(RefractionSlider(value: 50, onChanged: (_) {}), width: 200),
    );
    final ringPaint = paints
      ..something(
        (method, arguments) =>
            method == #drawRRect &&
            (arguments[1] as Paint).style == PaintingStyle.stroke &&
            (arguments[1] as Paint).color.toARGB32() ==
                colors.ring.toARGB32() &&
            (arguments[0] as RRect).width == 24,
      );
    expect(find.byType(Slider), isNot(ringPaint));
    await press(tester, LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.byType(Slider), ringPaint);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpAndSettle();
    expect(find.byType(Slider), isNot(ringPaint));
  });

  testWidgets('every key moves it, by one step or by a page', (tester) async {
    final heard = <double>[];
    await tester.pumpWidget(
      themed(
        RefractionSlider(
          initialValue: 40,
          max: 100,
          step: 5,
          onChanged: heard.add,
        ),
      ),
    );
    await press(tester, LogicalKeyboardKey.tab);
    for (final (key, value) in [
      (LogicalKeyboardKey.arrowRight, 45),
      (LogicalKeyboardKey.arrowUp, 50),
      (LogicalKeyboardKey.arrowLeft, 45),
      (LogicalKeyboardKey.arrowDown, 40),
      (LogicalKeyboardKey.pageUp, 50),
      (LogicalKeyboardKey.pageDown, 40),
      (LogicalKeyboardKey.end, 100),
      (LogicalKeyboardKey.home, 0),
    ]) {
      await press(tester, key);
      expect(heard.last, value, reason: key.keyLabel);
    }
    // At its end it has nothing to say.
    final said = heard.length;
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(heard, hasLength(said));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.alt);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.alt);
    expect(heard, hasLength(said));
  });

  testWidgets('an arrow moves the thumb the way it points, also right to '
      'left', (tester) async {
    final heard = <double>[];
    await tester.pumpWidget(
      themed(
        RefractionSlider(initialValue: 50, onChanged: heard.add),
        direction: TextDirection.rtl,
      ),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(heard.single, 49);
  });

  testWidgets('takes only the values that are a step apart', (tester) async {
    final heard = <double>[];
    Widget slider({double min = 0, double max = 1, double? step = 0.1}) =>
        themed(
          RefractionSlider(
            key: UniqueKey(),
            min: min,
            max: max,
            step: step,
            onChanged: heard.add,
          ),
          width: 218,
        );
    // The thumb can go from 9 to 209.
    Future<double> tap(double share) async {
      await tester.tapAt(
        tester.getTopLeft(finder) + Offset(9 + 200 * share, 20),
      );
      await tester.pumpAndSettle();
      return heard.last;
    }

    await tester.pumpWidget(slider());
    expect(await tap(0.31), 0.3);
    await tester.pumpWidget(slider(min: 0.25, max: 2.25, step: 0.5));
    expect(await tap(0.26), 0.75);
    // The last step does not reach the end.
    await tester.pumpWidget(slider(max: 110, step: 30));
    expect(await tap(1), 90);
    await tester.pumpWidget(
      themed(const RefractionSlider(value: 200, max: 110, step: 30)),
    );
    expect(tester.widget<Slider>(find.byType(Slider)).value, 90);
  });

  testWidgets('keeps a value outside of its range at the end', (tester) async {
    await tester.pumpWidget(
      themed(RefractionSlider(value: 7, max: 5, onChanged: (_) {})),
    );
    expect(tester.widget<Slider>(find.byType(Slider)).value, 5);
  });

  testWidgets('tells a screen reader its name, its value and what to do', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final heard = <double>[];
    await tester.pumpWidget(
      themed(
        RefractionSlider(
          semanticLabel: 'Volume',
          initialValue: 50,
          onChanged: heard.add,
        ),
      ),
    );
    expect(
      tester.getSemantics(finder),
      isSemantics(
        label: 'Volume',
        isSlider: true,
        value: '50',
        increasedValue: '51',
        decreasedValue: '49',
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    tester.semantics.increase(find.semantics.byLabel('Volume'));
    expect(heard.single, 51);

    await tester.pumpWidget(
      themed(
        RefractionSlider(
          semanticLabel: 'Warmth',
          semanticFormatterCallback: (value) => '${value.round()} degrees',
          value: 20,
          max: 30,
          disabled: true,
          onChanged: heard.add,
        ),
      ),
    );
    expect(
      tester.getSemantics(finder),
      isSemantics(
        label: 'Warmth',
        value: '20 degrees',
        hasEnabledState: true,
        isEnabled: false,
        hasIncreaseAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('has the name of its field', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Volume',
          child: RefractionSlider(value: 50, onChanged: (_) {}),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Volume')),
      isSemantics(isSlider: true, value: '50'),
    );
    handle.dispose();
  });

  testWidgets('a mouse gets a halo, and the keys go on from its press', (
    tester,
  ) async {
    final primary = RefractionThemeData.minimalLight().colors.primary;
    await tester.pumpWidget(
      themed(const RefractionSlider(initialValue: 50), width: 218),
    );
    PaintPattern halo(double reach, double alpha) => paints
      ..something(
        (method, arguments) =>
            method == #drawRRect &&
            (arguments[0] as RRect).width == 18 + 2 * reach &&
            (arguments[1] as Paint).color.toARGB32() ==
                primary.withValues(alpha: alpha).toARGB32(),
      );
    expect(find.byType(Slider), isNot(halo(5, 0.12)));
    final mouse = await hover(tester, finder);
    expect(find.byType(Slider), halo(5, 0.12));
    await mouse.down(tester.getCenter(finder));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), halo(7, 0.2));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.byType(Slider), halo(5, 0.12));
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 51);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the pointer on the label of its field gives the halo', (
    tester,
  ) async {
    final primary = RefractionThemeData.minimalLight().colors.primary;
    await tester.pumpWidget(
      themed(
        const RefractionField(
          label: 'Volume',
          child: RefractionSlider(initialValue: 50),
        ),
        width: 218,
      ),
    );
    final halo = paints
      ..something(
        (method, arguments) =>
            method == #drawRRect &&
            (arguments[0] as RRect).width == 18 + 2 * 5 &&
            (arguments[1] as Paint).color.toARGB32() ==
                primary.withValues(alpha: 0.12).toARGB32(),
      );
    expect(find.byType(Slider), isNot(halo));
    await hover(tester, find.text('Volume'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), halo);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'is as tall as a finger or a mouse needs',
    (tester) async {
      await tester.pumpWidget(themed(const RefractionSlider()));
      final byFinger = defaultTargetPlatform == TargetPlatform.android;
      expect(tester.getSize(finder).height, byFinger ? 40 : 20);
      await tester.pumpWidget(
        themed(
          const RefractionSlider(style: RefractionSliderStyle(height: 60)),
        ),
      );
      expect(tester.getSize(finder).height, 60);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('a disabled one is the same, but dimmed', (tester) async {
    final data = RefractionThemeData.minimalLight();
    double opacity() => tester
        .widget<Opacity>(
          find.descendant(of: finder, matching: find.byType(Opacity)),
        )
        .opacity;
    await tester.pumpWidget(themed(const RefractionSlider(value: 50)));
    expect(opacity(), data.disabledOpacity);
    expect(theme(tester).disabledActiveTrackColor, data.colors.primary);
    // One that keeps its value by itself needs nobody to tell.
    await tester.pumpWidget(themed(const RefractionSlider()));
    expect(opacity(), 1);
    await tester.pumpWidget(
      themed(
        const RefractionSlider(
          disabled: true,
          style: RefractionSliderStyle(disabledOpacity: 0.3),
        ),
      ),
    );
    expect(opacity(), 0.3);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    const given = Color(0xFF778899);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionSliderStyle(activeTrackColor: brand, trackHeight: 12),
      ],
    );
    Future<SliderThemeData> pump({
      RefractionSliderStyle? style,
      Color? activeColor,
    }) async {
      await tester.pumpWidget(
        themed(
          RefractionSlider(
            value: 50,
            onChanged: (_) {},
            style: style,
            activeColor: activeColor,
          ),
          theme: data,
        ),
      );
      return theme(tester);
    }

    expect((await pump()).activeTrackColor, brand);
    expect((await pump()).trackHeight, 12);

    const style = RefractionSliderStyle(activeTrackColor: own);
    expect((await pump(style: style)).activeTrackColor, own);
    expect((await pump(style: style)).trackHeight, 12);
    // The color of this one slider was there before its style.
    expect(
      (await pump(style: style, activeColor: given)).activeTrackColor,
      given,
    );

    await tester.pumpWidget(
      themed(RefractionSlider(value: 50, onChanged: (_) {})),
    );
    expect(
      theme(tester).activeTrackColor,
      RefractionThemeData.minimalLight().colors.primary,
    );
  });

  testWidgets('goes from 0 to 100 in steps of 1 unless told', (tester) async {
    final heard = <double>[];
    await tester.pumpWidget(
      themed(RefractionSlider(onChanged: heard.add), width: 218),
    );
    // The thumb can go from 9 to 209.
    await tester.tapAt(tester.getTopLeft(finder) + const Offset(71.4, 20));
    await tester.pumpAndSettle();
    expect(heard.single, 31);
    await press(tester, LogicalKeyboardKey.end);
    expect(heard.last, 100);
  });

  testWidgets('a page is a tenth of the range, or a step that is more', (
    tester,
  ) async {
    final heard = <double>[];
    await tester.pumpWidget(
      themed(
        RefractionSlider(initialValue: 25, step: 25, onChanged: heard.add),
      ),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.pageUp);
    expect(heard.single, 50);
  });

  testWidgets('the fill of the thumb ends under its outline', (tester) async {
    final data = RefractionThemeData.minimalLight();
    await tester.pumpWidget(
      themed(const RefractionSlider(value: 50), width: 218),
    );
    expect(
      find.byType(Slider),
      paints..something(
        (method, arguments) =>
            method == #drawRRect &&
            (arguments[0] as RRect).width == 16 &&
            (arguments[1] as Paint).color.toARGB32() ==
                data.colors.background.toARGB32(),
      ),
    );
  });
}
