import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  /// The thumb, where it lies in the switch.
  Rect thumb(WidgetTester tester) => tester
      .getRect(
        find.descendant(
          of: find.byType(AnimatedAlign),
          matching: find.byType(DecoratedBox),
        ),
      )
      .shift(-tester.getTopLeft(find.byType(RefractionSwitch)));

  expectReadableInEveryTheme(
    'a switch beside its label',
    () => Column(
      children: [
        for (final value in [false, true])
          RefractionField(
            label: 'Weekly summary',
            hint: 'Every Monday morning.',
            layout: RefractionFieldLayout.inline,
            child: RefractionSwitch(value: value, onChanged: (_) {}),
          ),
      ],
    ),
  );

  testWidgets('its state is seen in every theme', (tester) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      final page = data.colors.background;
      for (final value in [false, true]) {
        await tester.pumpWidget(
          themed(
            RefractionSwitch(value: value, onChanged: (_) {}),
            theme: data,
          ),
        );
        await tester.pumpAndSettle();
        final track = Color.alphaBlend(look(drawnBox(tester)).color!, page);
        final knob =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(AnimatedAlign),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration;
        expect(
          ColorMath.contrast(knob.color!, track),
          greaterThanOrEqualTo(3),
          reason: '$name, thumb, $value',
        );
        if (!value) {
          expect(
            ColorMath.contrast(track, page),
            greaterThanOrEqualTo(3),
            reason: '$name, track',
          );
        }
      }
    }
  });

  testWidgets('the thumb goes to the end the text runs to', (tester) async {
    for (final (direction, value, left) in [
      (TextDirection.ltr, false, 2.0),
      (TextDirection.ltr, true, 18.0),
      (TextDirection.rtl, false, 18.0),
      (TextDirection.rtl, true, 2.0),
    ]) {
      await tester.pumpWidget(
        themed(
          RefractionSwitch(value: value, onChanged: (_) {}),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        thumb(tester),
        Rect.fromLTWH(left, 2, 16, 16),
        reason: '$direction, $value',
      );
    }
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionSwitchStyle(
          checkedTrackColor: brand,
          borderRadius: BorderRadius.zero,
          width: 52,
          height: 32,
          gap: 4,
        ),
      ],
    );
    Future<void> pump({RefractionSwitchStyle? style}) async {
      await tester.pumpWidget(
        themed(
          RefractionSwitch(value: true, onChanged: (_) {}, style: style),
          theme: data,
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump();
    expect(look(drawnBox(tester)).color, brand);
    expect(look(drawnBox(tester)).borderRadius, BorderRadius.zero);
    // The thumb follows the track.
    expect(thumb(tester), const Rect.fromLTWH(24, 4, 24, 24));

    await pump(style: const RefractionSwitchStyle(checkedTrackColor: own));
    expect(look(drawnBox(tester)).color, own);
    expect(look(drawnBox(tester)).borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(RefractionSwitch(value: true, onChanged: (_) {})),
    );
    expect(
      look(drawnBox(tester)).color,
      RefractionThemeData.minimalLight().colors.primary,
    );
  });

  testWidgets('its focus ring moves nothing', (tester) async {
    await tester.pumpWidget(
      themed(RefractionSwitch(value: false, onChanged: (_) {})),
    );
    final before = tester.getRect(find.byType(RefractionSwitch));
    await press(tester, LogicalKeyboardKey.tab);
    expect(ring(drawnBox(tester))!.strokeInset, -2);
    expect(tester.getRect(find.byType(RefractionSwitch)), before);
  });
}
