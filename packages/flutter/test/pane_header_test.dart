import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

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
    expect(
      tester.getSemantics(find.text('Priya Shah')),
      isSemantics(
        label: 'Priya Shah\nOnline',
        hint: 'Show contact details',
        isHeader: true,
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.text('Online'));
    expect(presses, 1);

    Container block() => tester.widget(
      find
          .ancestor(of: find.text('Online'), matching: find.byType(Container))
          .first,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      (block().foregroundDecoration! as BoxDecoration).border!.top.color,
      theme.colors.ring,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Online')));
    await tester.pump();
    expect((block().decoration! as BoxDecoration).color, theme.colors.accent);
    semantics.dispose();
  });
}
