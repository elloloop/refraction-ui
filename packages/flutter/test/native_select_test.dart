import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// The web's `NativeSelect` is [RefractionSelect] here: its behaviour, and the
/// compact sizes.
void main() {
  const items = [
    DropdownMenuItem(value: 'ada', child: Text('Ada Lovelace')),
    DropdownMenuItem(value: 'alan', child: Text('Alan Turing')),
    DropdownMenuItem(value: 'grace', child: Text('Grace Hopper')),
  ];
  final chosen = <String?>[];
  setUp(chosen.clear);

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
  }) => MaterialApp(
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: direction,
        child: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: app!,
        ),
      ),
    ),
    home: Scaffold(
      body: Center(child: SizedBox(width: 220, child: child)),
    ),
  );

  Widget select({RefractionSelectSize? size, bool disabled = false}) =>
      RefractionSelect<String>(
        items: items,
        value: 'ada',
        size: size,
        disabled: disabled,
        onChanged: chosen.add,
      );

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('opens and chooses by keyboard; Escape gives the focus back', (
    tester,
  ) async {
    await tester.pumpWidget(app(select(size: RefractionSelectSize.sm)));
    await key(tester, LogicalKeyboardKey.tab);
    final from = FocusManager.instance.primaryFocus;
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Grace Hopper'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Grace Hopper'), findsNothing);
    expect(FocusManager.instance.primaryFocus, from);

    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    expect(chosen, ['alan']);
  });

  testWidgets('a press outside closes it without choosing', (tester) async {
    await tester.pumpWidget(app(select()));
    await tester.tap(find.text('Ada Lovelace'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Grace Hopper'), findsNothing);
    expect(chosen, isEmpty);
  });

  testWidgets('the pointer over it shows the ring colour', (tester) async {
    await tester.pumpWidget(app(select(size: RefractionSelectSize.sm)));
    Color edge() =>
        (tester
                    .widget<Container>(
                      find
                          .descendant(
                            of: find.byType(RefractionSelect<String>),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .border!
            .top
            .color;
    final colors = RefractionThemeData.minimalLight().colors;
    expect(edge(), colors.input);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Ada Lovelace')));
    await tester.pump();
    expect(edge(), colors.ring);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(edge(), colors.input);
  });

  testWidgets('each size has its height', (tester) async {
    for (final (size, height) in [
      (RefractionSelectSize.sm, 32.0),
      (RefractionSelectSize.defaultSize, 36.0),
      (RefractionSelectSize.lg, 40.0),
      (null, 50.0),
    ]) {
      await tester.pumpWidget(app(select(size: size)));
      expect(
        tester.getSize(find.byType(RefractionSelect<String>)).height,
        height,
      );
    }
  });

  testWidgets('disabled, it does not open', (tester) async {
    await tester.pumpWidget(
      app(select(size: RefractionSelectSize.lg, disabled: true)),
    );
    await tester.tap(find.text('Ada Lovelace'));
    await tester.pumpAndSettle();
    expect(find.text('Grace Hopper'), findsNothing);
  });

  testWidgets('a compact one grows with large text, in both directions', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        app(
          select(size: RefractionSelectSize.sm),
          direction: direction,
          scale: 3,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(RefractionSelect<String>)).height,
        greaterThan(32),
      );
    }
  });
}
