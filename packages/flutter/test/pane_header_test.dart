import 'dart:ui' show PointerDeviceKind, SemanticsFlag;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  final theme = RefractionThemeData.minimalLight();

  Widget app(Widget child, {double width = 400, double textScale = 1}) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: RefractionTheme(
            data: theme,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      );

  double height(WidgetTester tester) =>
      tester.getSize(find.byType(RefractionPaneHeader)).height;

  testWidgets('has one height, which grows with the text size', (tester) async {
    await tester.pumpWidget(app(const RefractionPaneHeader(title: Text('A'))));
    expect(height(tester), 56);

    const full = RefractionPaneHeader(title: Text('A'), subtitle: Text('b'));
    await tester.pumpWidget(app(full));
    expect(height(tester), 56);
    await tester.pumpWidget(app(full, textScale: 0.8));
    expect(height(tester), 56);
    await tester.pumpWidget(app(full, textScale: 2));
    expect(height(tester), 112);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      app(const RefractionPaneHeader(title: Text('A'), height: 64)),
    );
    expect(height(tester), 64);
  });

  testWidgets('cuts the title short and keeps the controls whole', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionPaneHeader(
          leading: SizedBox(key: Key('back'), width: 44, height: 44),
          avatar: SizedBox(key: Key('avatar'), width: 32, height: 32),
          title: Text('A very long conversation title that cannot fit'),
          actions: [SizedBox(key: Key('call'), width: 44, height: 44)],
        ),
        width: 200,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const Key('back'))).width, 44);
    expect(tester.getSize(find.byKey(const Key('avatar'))).width, 32);
    expect(tester.getTopRight(find.byKey(const Key('call'))).dx, 192);
  });

  testWidgets('reads its title as a heading', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(const RefractionPaneHeader(title: Text('Messages'))),
    );
    expect(
      tester.getSemantics(find.text('Messages')),
      isSemantics(label: 'Messages', isHeader: true, isButton: false),
    );
    expect(tester.getSemantics(find.text('Messages')).headingLevel, 2);
    semantics.dispose();
  });

  testWidgets('the title block is one button when it can be pressed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var presses = 0;
    await tester.pumpWidget(
      app(
        RefractionPaneHeader(
          title: const Text('Priya Shah'),
          subtitle: const Text('Online'),
          titleHint: 'Show contact details',
          onTitlePressed: () => presses++,
        ),
      ),
    );
    // A button in a heading, not the two as one.
    expect(
      tester.getSemantics(find.text('Priya Shah')),
      isSemantics(
        label: 'Priya Shah\nOnline',
        hint: 'Show contact details',
        isHeader: false,
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(find.semantics.byFlag(SemanticsFlag.isHeader), findsOne);
    await tester.tap(find.text('Online'));
    expect(presses, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final ring = tester
        .widgetList<DecoratedBox>(
          find.ancestor(
            of: find.text('Online'),
            matching: find.byType(DecoratedBox),
          ),
        )
        .firstWhere((box) => box.position == DecorationPosition.foreground);
    expect(
      (ring.decoration as BoxDecoration).border!.top.color,
      theme.colors.ring,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Online')));
    await tester.pumpAndSettle();
    final block = tester.widget<Container>(
      find
          .ancestor(of: find.text('Online'), matching: find.byType(Container))
          .first,
    );
    expect((block.decoration! as BoxDecoration).color, theme.colors.muted);
    semantics.dispose();
  });

  /// [child] in a theme that has [themed] as its own style.
  Widget styled(Widget child, [RefractionComponentStyle<dynamic>? themed]) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: [?themed],
          ),
          child: Scaffold(
            body: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      );

  BoxDecoration bar(WidgetTester tester) =>
      tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(RefractionPaneHeader),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  expectReadableInEveryTheme(
    'a pane header',
    () => Column(
      children: [
        const RefractionPaneHeader(title: Text('Inbox')),
        RefractionPaneHeader(
          title: const Text('Release planning'),
          subtitle: const Text('12 members'),
          onTitlePressed: () {},
        ),
      ],
    ),
  );

  testWidgets('its style goes before the theme, and the theme before tokens', (
    tester,
  ) async {
    const red = Color(0xFFB00020);
    const blue = Color(0xFF0040C0);
    await tester.pumpWidget(
      styled(const RefractionPaneHeader(title: Text('A'))),
    );
    expect(bar(tester).color, theme.colors.background);

    const themed = RefractionPaneHeaderStyle(background: red, borderColor: red);
    await tester.pumpWidget(
      styled(const RefractionPaneHeader(title: Text('A')), themed),
    );
    expect(bar(tester).color, red);

    await tester.pumpWidget(
      styled(
        const RefractionPaneHeader(
          title: Text('A'),
          style: RefractionPaneHeaderStyle(background: blue),
        ),
        themed,
      ),
    );
    expect(bar(tester).color, blue);
    expect(bar(tester).border!.bottom.color, red);
  });

  testWidgets('a theme sets the height that panes share, and one bar its own', (
    tester,
  ) async {
    const themed = RefractionPaneHeaderStyle(height: 60);
    await tester.pumpWidget(
      styled(const RefractionPaneHeader(title: Text('A')), themed),
    );
    expect(height(tester), 60);
    await tester.pumpWidget(
      styled(const RefractionPaneHeader(title: Text('A'), height: 48), themed),
    );
    expect(height(tester), 48);
  });

  testWidgets('has the lines of the web, and a style sets the time of a fill', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionPaneHeader(
          title: const Text('A'),
          subtitle: const Text('b'),
          onTitlePressed: () {},
          style: const RefractionPaneHeaderStyle(
            duration: Duration(milliseconds: 40),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.text('A')).height, 20);
    expect(tester.getSize(find.text('b')).height, 16);
    expect(
      tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).duration,
      const Duration(milliseconds: 40),
    );
  });

  testWidgets('a title stands on one line whether it is a button or not', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionPaneHeader(title: Text('A'))));
    expect(tester.getTopLeft(find.text('A')).dx, 16);
    await tester.pumpWidget(
      app(RefractionPaneHeader(title: const Text('A'), onTitlePressed: () {})),
    );
    expect(tester.getTopLeft(find.text('A')).dx, 16);
  });
}
