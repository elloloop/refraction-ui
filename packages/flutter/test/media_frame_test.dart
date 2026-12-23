import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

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
}
