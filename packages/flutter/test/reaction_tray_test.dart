import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

final _options = [
  for (var i = 0; i < 10; i++)
    RefractionReactionOption(
      id: '$i',
      glyph: Text('g$i'),
      label: 'Reaction $i',
      isActive: i == 1,
    ),
];

void main() {
  String focused() {
    final context = FocusManager.instance.primaryFocus!.context!;
    return (find
                .descendant(
                  of: find.byWidget(context.widget),
                  matching: find.byWidgetPredicate(
                    (w) => w is Semantics && w.properties.label != null,
                  ),
                )
                .evaluate()
                .first
                .widget
            as Semantics)
        .properties
        .label!;
  }

  testWidgets('it shows a few, and the rest on a press', (tester) async {
    await tester.pumpWidget(themed(RefractionReactionTray(options: _options)));
    expect(find.text('g5'), findsOneWidget);
    expect(find.text('g6'), findsNothing);
    await tester.tap(find.byTooltip('More reactions'));
    await tester.pumpAndSettle();
    expect(find.text('g9'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Fewer reactions')),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
    );
    // The rest start under the first.
    expect(
      tester.getCenter(find.text('g6')).dx,
      tester.getCenter(find.text('g0')).dx,
    );
    await tester.tap(find.byTooltip('Fewer reactions'));
    await tester.pumpAndSettle();
    expect(find.text('g6'), findsNothing);
  });

  testWidgets('it shows where the mouse is', (tester) async {
    await tester.pumpWidget(themed(RefractionReactionTray(options: _options)));
    await hover(tester, find.text('g0'));
    final cell = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: find.text('g0'),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect(
      (cell.decoration! as BoxDecoration).color,
      RefractionThemeData.minimalLight().colors.accent,
    );
  });

  testWidgets('there is no button when all of them fit', (tester) async {
    await tester.pumpWidget(
      themed(RefractionReactionTray(options: _options.sublist(0, 6))),
    );
    expect(find.text('g5'), findsOneWidget);
    expect(find.byTooltip('More reactions'), findsNothing);
  });

  testWidgets('it can show only the button', (tester) async {
    await tester.pumpWidget(
      themed(RefractionReactionTray(options: _options, inlineCount: 0)),
    );
    expect(find.text('g0'), findsNothing);
    expect(find.byTooltip('More reactions'), findsOneWidget);
  });

  testWidgets('a narrow place has fewer in a row', (tester) async {
    await tester.pumpWidget(
      themed(
        width: 160,
        RefractionReactionTray(options: _options, initiallyExpanded: true),
      ),
    );
    expect(tester.takeException(), isNull);
    double dy(String text) => tester.getCenter(find.text(text)).dy;
    expect(dy('g0'), dy('g1'));
    expect(dy('g2'), greaterThan(dy('g1')));
    expect(find.text('g9'), findsOneWidget);
  });

  testWidgets('it takes the room it needs where there is no limit', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        UnconstrainedBox(child: RefractionReactionTray(options: _options)),
      ),
    );
    expect(find.text('g5'), findsOneWidget);
  });

  testWidgets('the sizes come from the widget, then from the style', (
    tester,
  ) async {
    Future<(double, double, double)> sizes([
      double? cell,
      double? glyph,
    ]) async {
      await tester.pumpWidget(
        themed(
          RefractionReactionTray(
            key: UniqueKey(),
            options: _options,
            cellSize: cell,
            glyphSize: glyph,
            style: const RefractionReactionTrayStyle(
              cellSize: 50,
              glyphSize: 60,
              iconSize: 12,
            ),
          ),
        ),
      );
      final box = find.ancestor(
        of: find.text('g0'),
        matching: find.byType(AnimatedContainer),
      );
      return (
        tester.getSize(box).width,
        DefaultTextStyle.of(tester.element(find.text('g0'))).style.fontSize!,
        tester.getSize(findLineIcon(RefractionIcons.chevronDown)).width,
      );
    }

    expect(await sizes(), (50, 50, 12), reason: 'a glyph fits in its cell');
    expect(await sizes(56, 32), (56, 32, 12));
  });

  testWidgets('a press chooses, and the glyph grows for a moment', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionReactionTray(
          options: _options,
          onSelected: (option) => chosen.add(option.id),
        ),
      ),
    );
    double scale() => tester
        .widget<AnimatedScale>(
          find.ancestor(
            of: find.text('g2'),
            matching: find.byType(AnimatedScale),
          ),
        )
        .scale;
    await tester.tap(find.text('g2'));
    await tester.pump();
    expect(chosen, ['2']);
    expect(scale(), 1.25);
    await tester.pump(const Duration(milliseconds: 180));
    expect(scale(), 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Reaction 1')),
      isSemantics(
        label: 'Reaction 1',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasToggledState: false,
      ),
    );
  });

  testWidgets('nothing moves for a reader who wants less motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: RefractionReactionTray(options: _options),
          ),
        ),
      ),
    );
    await tester.tap(find.text('g2'));
    await tester.tap(find.byTooltip('More reactions'));
    await tester.pump();
    expect(
      tester.widgetList<AnimatedScale>(find.byType(AnimatedScale)),
      everyElement(isA<AnimatedScale>().having((s) => s.scale, 'scale', 1)),
    );
    expect(find.text('g9'), findsOneWidget);
  });

  testWidgets('the arrow keys move inside it, and Tab leaves it', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        Column(
          children: [
            RefractionReactionTray(
              options: _options,
              autofocus: true,
              initiallyExpanded: true,
            ),
            TextButton(onPressed: () {}, child: const Text('after')),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(focused(), 'Reaction 0');
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }

    await press(LogicalKeyboardKey.arrowLeft);
    expect(focused(), 'Reaction 0');
    await press(LogicalKeyboardKey.arrowRight);
    expect(focused(), 'Reaction 1');
    await press(LogicalKeyboardKey.arrowDown);
    expect(focused(), 'Reaction 7');
    await press(LogicalKeyboardKey.arrowDown);
    expect(focused(), 'Reaction 7');
    await press(LogicalKeyboardKey.end);
    expect(focused(), 'Reaction 9');
    await press(LogicalKeyboardKey.home);
    expect(focused(), 'Reaction 6');
    await press(LogicalKeyboardKey.arrowUp);
    expect(focused(), 'Reaction 0');
    await press(LogicalKeyboardKey.arrowUp);
    expect(focused(), 'Reaction 0');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await press(LogicalKeyboardKey.end);
    expect(focused(), 'Reaction 9');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

    await press(LogicalKeyboardKey.tab);
    expect(
      Focus.of(tester.element(find.text('after'))).hasPrimaryFocus,
      isTrue,
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await press(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(focused(), 'Reaction 9', reason: 'back where it was');
  });

  testWidgets('from right to left the arrows go the other way', (tester) async {
    await tester.pumpWidget(
      themed(
        direction: TextDirection.rtl,
        RefractionReactionTray(options: _options, autofocus: true),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(focused(), 'Reaction 1');
  });

  testWidgets('it survives fewer reactions, with the focus on one', (
    tester,
  ) async {
    Widget tray(int count) => themed(
      RefractionReactionTray(
        options: _options.sublist(0, count),
        autofocus: true,
      ),
    );
    await tester.pumpWidget(tray(6));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    await tester.pumpWidget(tray(2));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(focused(), 'Reaction 0', reason: 'where it was before');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(focused(), 'Reaction 1');
    await tester.pumpWidget(tray(0));
    expect(tester.takeException(), isNull);
  });

  expectReadableInEveryTheme(
    'a tray of reactions',
    () => RefractionReactionTray(options: _options, initiallyExpanded: true),
    size: const Size(420, 200),
  );

  testWidgets('its style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themeColor = Color(0xFF445566);
    Future<(Color?, Color?)> drawn(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionReactionTrayStyle? style,
    ]) async {
      await tester.pumpWidget(
        themed(
          theme: RefractionThemeData.light().copyWith(componentStyles: styles),
          RefractionReactionTray(
            key: UniqueKey(),
            options: _options,
            style: style,
          ),
        ),
      );
      Color? color(Finder box) =>
          (tester.widget<AnimatedContainer>(box).decoration! as BoxDecoration)
              .color;
      final surface = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(RefractionReactionTray),
              matching: find.byWidgetPredicate(
                (w) => w is Container && w.decoration is BoxDecoration,
              ),
            )
            .first,
      );
      return (
        (surface.decoration! as BoxDecoration).color,
        color(
          find.ancestor(
            of: find.text('g1'),
            matching: find.byType(AnimatedContainer),
          ),
        ),
      );
    }

    final colors = RefractionThemeData.light().colors;
    final tokens = await drawn([]);
    expect(tokens.$1, colors.popover);
    expect(tokens.$2, isNot(themeColor));

    const styles = <RefractionComponentStyle<dynamic>>[
      RefractionMenuStyle(background: themeColor),
      RefractionReactionTrayStyle(selectedBackground: themeColor),
    ];
    expect(await drawn(styles), (themeColor, themeColor));
    expect(
      await drawn(
        styles,
        const RefractionReactionTrayStyle(
          menu: RefractionMenuStyle(background: own),
          selectedBackground: own,
        ),
      ),
      (own, own),
    );
  });

  testWidgets('a stretched tray hugs its columns, and grows with the text', (
    tester,
  ) async {
    Finder surface() => find
        .ancestor(of: find.text('g0'), matching: find.byType(Container))
        .last;
    Future<double> width(double scale) async {
      await tester.pumpWidget(
        themed(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: SizedBox(
              width: 600,
              child: RefractionReactionTray(options: _options.sublist(0, 3)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(surface()).width;
    }

    final plain = await width(1);
    expect(plain, lessThan(200));
    expect(await width(1.5), greaterThan(plain + 60));
  });

  testWidgets('fits a narrow place, right to left, with large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        direction: TextDirection.rtl,
        width: 320,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SingleChildScrollView(
            child: RefractionReactionTray(
              options: _options,
              initiallyExpanded: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
