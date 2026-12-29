import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/line_icons.dart'
    show debugRefractionIcons;

const _key = Key('icon');

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    Directionality(
      textDirection: direction,
      child: Center(
        child: RepaintBoundary(key: _key, child: child),
      ),
    );

Finder get _paint => find.descendant(
  of: find.byType(RefractionIcon),
  matching: find.byType(CustomPaint),
);

void main() {
  test('every shape has its own name and stays inside its square', () {
    final names = <String>{};
    for (final shape in debugRefractionIcons) {
      expect(names.add(shape.name), isTrue, reason: 'two called ${shape.name}');
      final bounds = shape.bounds;
      expect(bounds.isEmpty, isFalse, reason: shape.name);
      // The handset is turned as a whole, so its ends reach past the corners,
      // which nothing cuts off.
      if (shape == RefractionIcons.hangUp) continue;
      // A line may run to the very edge, where its width is cut a little.
      final square = (Offset.zero & Size.square(shape.boxSize)).inflate(0.5);
      expect(
        square.contains(bounds.topLeft) && square.contains(bounds.bottomRight),
        isTrue,
        reason: '${shape.name} covers $bounds of ${shape.boxSize}',
      );
    }
  });

  testWidgets('takes its size, colour and opacity from the icon theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const IconTheme(
          data: IconThemeData(size: 18, color: Color(0xFF102030), opacity: 0.5),
          child: RefractionIcon(RefractionIcons.check),
        ),
      ),
    );

    expect(tester.getSize(find.byType(RefractionIcon)), const Size.square(18));
    expect(
      _paint,
      paints..path(
        color: const Color(0xFF102030).withValues(alpha: 0.5),
        style: PaintingStyle.stroke,
        strokeWidth: 2,
      ),
    );
  });

  testWidgets('takes its own size and colour before the theme', (tester) async {
    await tester.pumpWidget(
      _host(
        const RefractionIcon(
          RefractionIcons.check,
          size: 32,
          color: Color(0xFF00FF00),
          strokeWidth: 3,
        ),
      ),
    );

    expect(tester.getSize(find.byType(RefractionIcon)), const Size.square(32));
    expect(
      _paint,
      paints..path(color: const Color(0xFF00FF00), strokeWidth: 3),
    );
  });

  testWidgets('is 24 where nothing says a size', (tester) async {
    await tester.pumpWidget(_host(const RefractionIcon(RefractionIcons.check)));

    expect(tester.getSize(find.byType(RefractionIcon)), const Size.square(24));
  });

  testWidgets('is silent to a screen reader unless it has a label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(const RefractionIcon(RefractionIcons.check, semanticLabel: 'Done')),
    );
    expect(find.bySemanticsLabel('Done'), findsOneWidget);

    await tester.pumpWidget(_host(const RefractionIcon(RefractionIcons.check)));
    expect(find.bySemanticsLabel('Done'), findsNothing);
    semantics.dispose();
  });

  testWidgets('is flipped from right to left only where asked', (tester) async {
    Future<bool> flipped(bool mirrors, TextDirection direction) async {
      await tester.pumpWidget(
        _host(
          RefractionIcon(RefractionIcons.chevronRight, mirrorsInRtl: mirrors),
          direction: direction,
        ),
      );
      final canvas = _paint;
      var mirrored = false;
      expect(
        canvas,
        paints..everything((method, arguments) {
          if (method == #scale && arguments.first == -1.0) mirrored = true;
          return true;
        }),
      );
      return mirrored;
    }

    expect(await flipped(true, TextDirection.rtl), isTrue);
    expect(await flipped(true, TextDirection.ltr), isFalse);
    expect(await flipped(false, TextDirection.rtl), isFalse);
  });
}
