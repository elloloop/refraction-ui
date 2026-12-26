import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/button_look.dart';
import 'package:refraction_ui/src/internal/theme_measures.dart';

/// Wraps [child] under a [RefractionTheme] carrying [data].
Widget _app(RefractionThemeData data, Widget child) {
  return MaterialApp(
    home: RefractionTheme(
      data: data,
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

BoxDecoration _decorationOf(WidgetTester tester, Finder container) {
  return tester.widget<Container>(container).decoration! as BoxDecoration;
}

void main() {
  group('RefractionButton reads the scale', () {
    testWidgets('corner radius comes from radiusMd, not the flat base', (
      tester,
    ) async {
      final data = RefractionThemeData(
        colors: RefractionColors.light,
        borderRadius: 8,
        radiusMd: 21,
      );
      await tester.pumpWidget(
        _app(data, RefractionButton(onPressed: () {}, child: const Text('Go'))),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(RefractionButton),
          matching: find.byType(Container),
        ),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(21));
    });

    testWidgets('min height comes from controlHeightMd', (tester) async {
      final data = RefractionThemeData(
        colors: RefractionColors.light,
        controlHeightMd: 50,
      );
      await tester.pumpWidget(
        _app(data, RefractionButton(onPressed: () {}, child: const Text('Go'))),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(RefractionButton),
          matching: find.byType(Container),
        ),
      );
      expect(container.constraints!.minHeight, 50);
    });

    testWidgets('horizontal padding comes from the spacing scale', (
      tester,
    ) async {
      final data = RefractionThemeData(
        colors: RefractionColors.light,
        spacingLg: 30,
      );
      await tester.pumpWidget(
        _app(data, RefractionButton(onPressed: () {}, child: const Text('Go'))),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(RefractionButton),
          matching: find.byType(Container),
        ),
      );
      expect(
        container.padding,
        const EdgeInsets.symmetric(horizontal: 30, vertical: 4),
      );
    });
  });

  group('RefractionCard reads the scale', () {
    testWidgets('corner radius comes from radiusLg', (tester) async {
      final data = RefractionThemeData(
        colors: RefractionColors.light,
        borderRadius: 8,
        radiusLg: 30,
      );
      await tester.pumpWidget(
        _app(data, const RefractionCard(child: Text('body'))),
      );

      final decoration = _decorationOf(
        tester,
        find.descendant(
          of: find.byType(RefractionCard),
          matching: find.byType(Container),
        ),
      );
      expect(decoration.borderRadius, BorderRadius.circular(30));
    });

    testWidgets('box shadow comes from elevationSm', (tester) async {
      const shadow = [BoxShadow(color: Color(0xFF123456), blurRadius: 7)];
      final data = RefractionThemeData(
        colors: RefractionColors.light,
        elevationSm: shadow,
      );
      await tester.pumpWidget(
        _app(data, const RefractionCard(child: Text('body'))),
      );

      final decoration = _decorationOf(
        tester,
        find.descendant(
          of: find.byType(RefractionCard),
          matching: find.byType(Container),
        ),
      );
      expect(decoration.boxShadow, shadow);
    });

    testWidgets('header padding comes from spacingXl', (tester) async {
      final data = RefractionThemeData(
        colors: RefractionColors.light,
        spacingXl: 40,
      );
      await tester.pumpWidget(
        _app(data, const RefractionCardHeader(child: Text('title'))),
      );

      final padding = tester.widget<Padding>(
        find
            .descendant(
              of: find.byType(RefractionCardHeader),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(padding.padding, const EdgeInsets.all(40));
    });
  });

  group('scale defaults keep components pixel-identical', () {
    testWidgets('a default theme renders the button at the base radius', (
      tester,
    ) async {
      final data = RefractionThemeData(
        colors: RefractionColors.light,
        borderRadius: 8,
      );
      await tester.pumpWidget(
        _app(data, RefractionButton(onPressed: () {}, child: const Text('Go'))),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(RefractionButton),
          matching: find.byType(Container),
        ),
      );
      final decoration = container.decoration! as BoxDecoration;
      // radiusMd defaulted to borderRadius, so the corner is unchanged.
      expect(decoration.borderRadius, BorderRadius.circular(8));
      expect(container.constraints!.minHeight, 40);
      expect(
        container.padding,
        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      );
    });

    testWidgets('a default theme renders the card at the base radius', (
      tester,
    ) async {
      final data = RefractionThemeData.light();
      await tester.pumpWidget(
        _app(data, const RefractionCard(child: Text('body'))),
      );

      final decoration = _decorationOf(
        tester,
        find.descendant(
          of: find.byType(RefractionCard),
          matching: find.byType(Container),
        ),
      );
      // radiusLg defaulted to borderRadius (8); elevationSm defaulted to the
      // theme's soft shadow stack.
      expect(decoration.borderRadius, BorderRadius.circular(8));
      expect(decoration.boxShadow, RefractionThemeData.light().softShadow);
    });
  });

  group('a component with a token of its own', () {
    testWidgets('a button has the corners and the shadow of the buttons', (
      tester,
    ) async {
      const shadow = [BoxShadow(blurRadius: 7)];
      final data = RefractionThemeData.light().copyWith(
        buttonRadius: 3,
        buttonShadow: shadow,
      );
      Future<BoxDecoration> look(RefractionButtonVariant variant) async {
        await tester.pumpWidget(
          _app(
            data,
            RefractionButton(
              key: ValueKey(variant),
              variant: variant,
              onPressed: () {},
              child: const Text('Go'),
            ),
          ),
        );
        return _decorationOf(
          tester,
          find.descendant(
            of: find.byType(RefractionButton),
            matching: find.byType(Container),
          ),
        );
      }

      final filled = await look(RefractionButtonVariant.primary);
      expect(filled.borderRadius, BorderRadius.circular(3));
      expect(filled.boxShadow, shadow);
      expect((await look(RefractionButtonVariant.outline)).boxShadow, shadow);
      // Without a box there is nothing to throw one.
      expect((await look(RefractionButtonVariant.ghost)).boxShadow, isEmpty);
    });

    test('the shadow of a button fades with it', () {
      final data = RefractionThemeData.light().copyWith(
        buttonShadow: const [BoxShadow(color: Color(0x80000000))],
        disabledOpacity: 0.5,
      );
      final [layer] = RefractionButtonVariant.primary.shadowIn(
        data,
        enabled: false,
      )!;
      expect(layer.color.a, closeTo(0x40 / 0xff, 0.01));
    });

    testWidgets('a card and a badge have their own corners', (tester) async {
      final data = RefractionThemeData.light().copyWith(
        radiusLg: 17,
        badgeRadius: 5,
        cardShadow: const [BoxShadow(blurRadius: 3)],
      );
      await tester.pumpWidget(
        _app(
          data,
          const RefractionCard(child: RefractionBadge(child: Text('New'))),
        ),
      );
      final boxes = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(RefractionCard),
              matching: find.byType(Container),
            ),
          )
          .map((container) => container.decoration)
          .whereType<BoxDecoration>()
          .toList();
      expect(boxes.first.borderRadius, BorderRadius.circular(17));
      expect(boxes.first.boxShadow, const [BoxShadow(blurRadius: 3)]);
      expect(boxes.last.borderRadius, BorderRadius.circular(5));
    });

    testWidgets('a field keeps its outline in a theme without outlines', (
      tester,
    ) async {
      final data = RefractionThemeData.light().copyWith(borderWidth: 0);
      await tester.pumpWidget(
        _app(
          data,
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () {},
            child: const Text('Go'),
          ),
        ),
      );
      final outline = _decorationOf(
        tester,
        find.descendant(
          of: find.byType(RefractionButton),
          matching: find.byType(Container),
        ),
      ).border!;
      expect((outline as Border).top.width, 1);
    });
  });

  group('the measures that components share', () {
    test('a row is a step less high than a control, and never too small', () {
      final data = RefractionThemeData.light();
      expect(data.rowHeight, 36);
      expect(data.copyWith(controlHeightMd: 44).rowHeight, 40);
      expect(data.copyWith(controlHeightMd: 20).rowHeight, 24);
    });

    test('a line that has to be there is at least a pixel wide', () {
      final data = RefractionThemeData.light();
      expect(data.copyWith(borderWidth: 0).lineWidth, 1);
      expect(data.copyWith(borderWidth: 2).lineWidth, 2);
    });
  });
}
