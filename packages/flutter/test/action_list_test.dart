import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void _nothing() {}

void main() {
  final theme = RefractionThemeData.minimalLight();

  Widget app(List<Widget> rows, {TargetPlatform? platform}) => MaterialApp(
    theme: ThemeData(platform: platform),
    home: RefractionTheme(
      data: theme,
      child: Scaffold(
        body: RefractionActionList(semanticLabel: 'Files', children: rows),
      ),
    ),
  );

  Container box(WidgetTester tester) => tester.widget(
    find
        .descendant(
          of: find.byType(RefractionActionListItem),
          matching: find.byType(Container),
        )
        .first,
  );

  testWidgets('a tap, Enter and Space each do the row action', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      app([
        RefractionActionListItem(
          title: const Text('Report'),
          onPressed: () => presses++,
        ),
      ]),
    );
    await tester.tap(find.text('Report'));
    expect(presses, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final ring = box(tester).foregroundDecoration! as BoxDecoration;
    expect(ring.border!.top.color, theme.colors.ring);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(presses, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(presses, 3);
  });

  testWidgets('keeps the line under a row, the last one without', (
    tester,
  ) async {
    await tester.pumpWidget(
      app([
        RefractionActionListItem(title: const Text('One'), onPressed: _nothing),
        RefractionActionListItem(title: const Text('Two'), onPressed: _nothing),
      ]),
    );
    final rows = find.byType(RefractionActionListItem);
    double held(int i) => tester
        .getSize(
          find.ancestor(of: rows.at(i), matching: find.byType(Container)).first,
        )
        .height;
    expect(held(0), tester.getSize(rows.at(0)).height + 1);
    expect(held(1), tester.getSize(rows.at(1)).height);
  });

  testWidgets('tints the row under the pointer', (tester) async {
    await tester.pumpWidget(
      app([
        RefractionActionListItem(title: const Text('Report'), onPressed: () {}),
      ]),
    );
    expect(box(tester).color, isNull);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Report')));
    await tester.pump();
    expect(box(tester).color, theme.colors.muted);
    await mouse.moveTo(const Offset(400, 500));
    await tester.pump();
    expect(box(tester).color, isNull);
  });

  testWidgets('a row without an action is faded and cannot be reached', (
    tester,
  ) async {
    await tester.pumpWidget(
      app([
        const RefractionActionListItem(
          title: Text('Archived'),
          onPressed: null,
        ),
      ]),
    );
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.5);
    await tester.tap(find.text('Archived'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(box(tester).foregroundDecoration, isNull);
  });

  testWidgets('reads as a list of buttons', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app([
        RefractionActionListItem(
          title: const Text('Report'),
          description: const Text('Updated today'),
          meta: const Text('Finance'),
          trailing: const Text('2 MB'),
          onPressed: () {},
        ),
        const RefractionActionListItem(
          title: Text('Archived'),
          onPressed: null,
        ),
      ]),
    );
    expect(
      tester.getSemantics(find.byType(RefractionActionList)).role,
      SemanticsRole.list,
    );
    expect(
      tester.getSemantics(find.text('Report')),
      isSemantics(
        label: 'Report\nUpdated today\nFinance\n2 MB',
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Archived')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    semantics.dispose();
  });

  testWidgets('is lower when compact, with a line between rows', (
    tester,
  ) async {
    final both = [
      RefractionActionListItem(title: const Text('One'), onPressed: () {}),
      RefractionActionListItem(
        title: const Text('Two'),
        density: RefractionActionListDensity.compact,
        onPressed: () {},
      ),
    ];
    await tester.pumpWidget(app(both, platform: TargetPlatform.macOS));
    final rows = find.byType(RefractionActionListItem);
    expect(
      tester.getSize(rows.first).height - tester.getSize(rows.last).height,
      8,
    );
    expect(
      tester.getTopLeft(rows.last).dy - tester.getBottomLeft(rows.first).dy,
      1,
    );

    // Under a finger no row is lower than 44.
    await tester.pumpWidget(app(both, platform: TargetPlatform.iOS));
    await tester.pumpAndSettle();
    expect(tester.getSize(rows.last).height, 44);
  });

  testWidgets('a row that opens another place is a link', (tester) async {
    await tester.pumpWidget(
      app([
        RefractionActionListItem(
          title: const Text('Report'),
          isLink: true,
          onPressed: () {},
        ),
      ]),
    );
    expect(
      tester.getSemantics(find.text('Report')),
      isSemantics(label: 'Report', isLink: true, isButton: false),
    );
  });

  testWidgets('a row takes its own style, then the list\'s, then the theme\'s, '
      'then the tokens', (tester) async {
    const own = Color(0xFF112233);
    const listed = Color(0xFF335577);
    const themed = Color(0xFF445566);
    Color? title(String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style.color;
    Future<void> pump(
      RefractionThemeData data, [
      RefractionActionListStyle? list,
      RefractionActionListStyle? row,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(
            body: RefractionActionList(
              style: list,
              children: [
                RefractionActionListItem(
                  title: const Text('One'),
                  style: row,
                  onPressed: () {},
                ),
                RefractionActionListItem(
                  title: const Text('Two'),
                  density: RefractionActionListDensity.compact,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await pump(theme);
    expect(title('One'), theme.colors.foreground);

    final data = theme.copyWith(
      componentStyles: const [
        RefractionActionListStyle(
          background: themed,
          titleTextStyle: TextStyle(color: themed),
          borderRadius: BorderRadius.all(Radius.circular(9)),
          densities: {
            RefractionActionListDensity.compact: RefractionActionListStyle(
              padding: EdgeInsets.all(3),
            ),
          },
        ),
      ],
    );
    await pump(data);
    expect(title('One'), themed);
    expect(box(tester).color, themed);
    expect(find.byType(ClipRRect), findsOneWidget);
    expect(tester.getTopLeft(find.text('Two')).dx, 3);

    const list = RefractionActionListStyle(
      titleTextStyle: TextStyle(color: listed),
    );
    await pump(
      data,
      list,
      const RefractionActionListStyle(titleTextStyle: TextStyle(color: own)),
    );
    expect(title('One'), own);
    expect(title('Two'), listed);
    expect(box(tester).color, themed);
  });

  expectReadableInEveryTheme(
    'an action list',
    () => RefractionActionList(
      children: [
        for (final density in RefractionActionListDensity.values)
          RefractionActionListItem(
            title: const Text('Report'),
            description: const Text('Updated today'),
            meta: const Text('Finance'),
            trailing: const Text('2 MB'),
            density: density,
            onPressed: () {},
          ),
      ],
    ),
  );

  testWidgets('sets lines as the web does, and rounds the end rows', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Scaffold(
            body: RefractionActionList(
              style: RefractionActionListStyle(
                borderRadius: BorderRadius.circular(9),
              ),
              children: const [
                RefractionActionListItem(
                  title: Text('Report'),
                  description: Text('Numbers'),
                  href: 'https://example.com',
                  onPressed: _nothing,
                ),
                RefractionActionListItem(title: Text('Notes')),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.text('Report')).height, 20);
    expect(tester.getSize(find.text('Numbers')).height, 16);
    final semantics = tester.ensureSemantics();
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.text('Report')), isSemantics(isLink: true));
    semantics.dispose();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final ring = tester
        .widgetList<Container>(find.byType(Container))
        .map((box) => box.foregroundDecoration)
        .whereType<BoxDecoration>()
        .single;
    expect(
      ring.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(9)),
    );
  });
}
