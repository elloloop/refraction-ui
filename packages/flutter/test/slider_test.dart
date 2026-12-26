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
        for (final value in [0.0, 0.4, 1.0])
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
      (TextDirection.ltr, 0.5, 100.0),
      (TextDirection.ltr, 1.0, 191.0),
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
    expect(value, closeTo(0.5, 0.001));

    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(value, greaterThan(0.5));
  });

  testWidgets('shows a ring only for the focus of the keyboard', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(
      themed(RefractionSlider(value: 0.5, onChanged: (_) {}), width: 200),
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

  testWidgets('a disabled one is the same, but dimmed', (tester) async {
    final data = RefractionThemeData.minimalLight();
    await tester.pumpWidget(themed(const RefractionSlider(value: 0.5)));
    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: finder, matching: find.byType(Opacity)),
          )
          .opacity,
      data.disabledOpacity,
    );
    expect(theme(tester).disabledActiveTrackColor, data.colors.primary);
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
            value: 0.5,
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
      themed(RefractionSlider(value: 0.5, onChanged: (_) {})),
    );
    expect(
      theme(tester).activeTrackColor,
      RefractionThemeData.minimalLight().colors.primary,
    );
  });
}
