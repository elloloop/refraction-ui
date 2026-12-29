import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  final colors = RefractionThemeData.minimalLight().colors;

  Widget app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
      MaterialApp(
        home: Directionality(
          textDirection: direction,
          child: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 320, child: child),
            ),
          ),
        ),
      );

  Color? surface(WidgetTester tester) =>
      (tester
                  .widget<Container>(
                    find
                        .descendant(
                          of: find.byType(RefractionMediaFrame),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration)
          .color;

  test('the font of a theme never stands in for its font for code', () {
    const type = RefractionTypography();
    expect(type.resolveFontFamily('Inter').fontBody, 'Inter');
    expect(type.resolveFontFamily('Inter').fontMono, isNull);
    expect(
      const RefractionTypography(
        fontMono: 'JetBrains Mono',
      ).resolveFontFamily('Inter').fontMono,
      'JetBrains Mono',
    );
  });

  testWidgets('is a square where the ratio cannot be used', (tester) async {
    for (final ratio in [0.0, -1.0, double.nan, double.infinity]) {
      await tester.pumpWidget(app(RefractionMediaFrame(aspectRatio: ratio)));
      expect(
        tester.getSize(find.byType(RefractionMediaFrame)),
        const Size(320, 320),
        reason: '$ratio',
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('keeps its shape without any media', (tester) async {
    await tester.pumpWidget(app(const RefractionMediaFrame()));
    expect(
      tester.getSize(find.byType(RefractionMediaFrame)),
      const Size(320, 320),
    );
    expect(surface(tester), colors.muted);

    await tester.pumpWidget(
      app(
        const RefractionMediaFrame(
          aspectRatio: 16 / 9,
          tone: RefractionMediaFrameTone.tertiary,
          label: Text('PNG'),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RefractionMediaFrame)),
      const Size(320, 180),
    );
    expect(surface(tester), colors.tertiary);
  });

  testWidgets('is filled by its media, which keeps its taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      app(
        RefractionMediaFrame(
          label: const Text('PNG'),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    // The frame's hairline is one pixel on each side.
    expect(tester.getSize(find.byType(GestureDetector)), const Size(318, 318));
    await tester.tapAt(tester.getCenter(find.text('PNG')));
    expect(taps, 1);
  });

  testWidgets('puts the caption in a corner that follows the text direction', (
    tester,
  ) async {
    const frame = RefractionMediaFrame(label: Text('PNG'));
    await tester.pumpWidget(app(frame));
    expect(tester.getCenter(find.text('PNG')).dx, lessThan(160));
    await tester.pumpWidget(app(frame, direction: TextDirection.rtl));
    expect(tester.getCenter(find.text('PNG')).dx, greaterThan(160));

    await tester.pumpWidget(
      app(
        const RefractionMediaFrame(
          label: Text('PNG'),
          labelAlignment: AlignmentDirectional.bottomEnd,
        ),
      ),
    );
    expect(tester.getCenter(find.text('PNG')).dx, greaterThan(160));
    expect(tester.getCenter(find.text('PNG')).dy, greaterThan(160));
  });

  testWidgets('keeps a long caption on one line, inside the frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 100,
              child: RefractionMediaFrame(
                label: Text('A caption that is wider than its frame'),
              ),
            ),
          ),
        ),
      ),
    );
    final caption = tester.getRect(
      find.text('A caption that is wider than its frame'),
    );
    expect(caption.right, lessThan(100));
    expect(caption.height, lessThan(24));
  });

  testWidgets('has digits of one width in its caption, with room around it', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const RefractionMediaFrame(label: Text('0:42'))),
    );
    final text = tester
        .widget<DefaultTextStyle>(
          find.descendant(
            of: find.byType(RefractionMediaFrame),
            matching: find.byType(DefaultTextStyle),
          ),
        )
        .style;
    expect(text.fontFeatures, const [FontFeature.tabularFigures()]);
    expect(text.fontSize, 11);
    expect(text.height, 1.25);
    final caption = tester.getRect(
      find
          .ancestor(of: find.text('0:42'), matching: find.byType(DecoratedBox))
          .first,
    );
    // The frame's hairline, and six in from it.
    expect(caption.topLeft, const Offset(7, 7));
    expect(
      tester.getTopLeft(find.text('0:42')) - caption.topLeft,
      const Offset(6, 2),
    );
  });

  testWidgets('can look different in one tone', (tester) async {
    Widget frame(RefractionMediaFrameTone tone) => app(
      RefractionMediaFrame(
        tone: tone,
        style: const RefractionMediaFrameStyle(
          radius: 0,
          tones: {
            RefractionMediaFrameTone.tertiary: RefractionMediaFrameStyle(
              background: Color(0xFF123456),
            ),
          },
        ),
      ),
    );
    await tester.pumpWidget(frame(RefractionMediaFrameTone.neutral));
    expect(surface(tester), colors.muted);
    await tester.pumpWidget(frame(RefractionMediaFrameTone.tertiary));
    expect(surface(tester), const Color(0xFF123456));
    expect(
      tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
      BorderRadius.zero,
    );
  });

  testWidgets('its own style wins over the theme, and that over the tokens', (
    tester,
  ) async {
    Widget themed({RefractionMediaFrameStyle? own, bool withStyle = true}) =>
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: withStyle
                  ? const [
                      RefractionMediaFrameStyle(
                        background: Color(0xFF123456),
                        radius: 30,
                      ),
                    ]
                  : const [],
            ),
            child: Center(
              child: SizedBox(
                width: 320,
                child: RefractionMediaFrame(
                  label: const Text('PNG'),
                  style: own,
                ),
              ),
            ),
          ),
        );
    BorderRadiusGeometry corners() =>
        tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius;
    final radius = RefractionThemeData.minimalLight().radiusSm;

    await tester.pumpWidget(themed(withStyle: false));
    expect(surface(tester), colors.muted);
    expect(corners(), BorderRadius.circular(radius - 1));

    await tester.pumpWidget(themed());
    expect(surface(tester), const Color(0xFF123456));
    expect(corners(), BorderRadius.circular(29));

    await tester.pumpWidget(
      themed(own: const RefractionMediaFrameStyle(radius: 0)),
    );
    expect(surface(tester), const Color(0xFF123456));
    expect(corners(), BorderRadius.zero);
  });

  expectReadableInEveryTheme(
    'a media frame',
    () => Wrap(
      children: [
        for (final tone in RefractionMediaFrameTone.values)
          for (final corner in const [
            AlignmentDirectional.topStart,
            AlignmentDirectional.bottomEnd,
          ])
            SizedBox(
              width: 200,
              child: RefractionMediaFrame(
                aspectRatio: 16 / 9,
                tone: tone,
                labelAlignment: corner,
                label: const Text('1920×1080'),
              ),
            ),
      ],
    ),
  );
}
