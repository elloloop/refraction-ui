import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

/// Three open files that can be opened and closed, the first with unsaved
/// changes.
class _Files extends StatefulWidget {
  const _Files({this.style});
  final RefractionEditorTabsStyle? style;

  @override
  State<_Files> createState() => _FilesState();
}

class _FilesState extends State<_Files> {
  var _files = ['one', 'two', 'three'];
  var _open = 'one';

  @override
  Widget build(BuildContext context) => RefractionEditorTabs(
    style: widget.style,
    activeId: _open,
    onSelect: (id) => setState(() => _open = id),
    onClose: (id) => setState(() {
      _files = [..._files]..remove(id);
      if (_open == id && _files.isNotEmpty) _open = _files.first;
    }),
    tabs: [
      for (final name in _files)
        EditorTabData(
          id: name,
          label: name,
          closable: true,
          dirty: name == 'one',
          icon: const Icon(Icons.code),
        ),
    ],
  );
}

Color _colorOf(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!.color!;

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionEditorTabs renders tabs correctly', (
    WidgetTester tester,
  ) async {
    final tabs = [
      const EditorTabData(id: 't1', label: 'File 1', dirty: true),
      const EditorTabData(id: 't2', label: 'File 2', closable: true),
    ];

    String? selectedTab;
    String? closedTab;

    await tester.pumpWidget(
      buildTestApp(
        RefractionEditorTabs(
          tabs: tabs,
          activeId: 't1',
          onSelect: (id) {
            selectedTab = id;
          },
          onClose: (id) {
            closedTab = id;
          },
        ),
      ),
    );

    // Labels render
    expect(find.text('File 1'), findsOneWidget);
    expect(find.text('File 2'), findsOneWidget);

    // Click on File 2
    await tester.tap(find.text('File 2'));
    await tester.pumpAndSettle();

    expect(selectedTab, equals('t2'));

    // Trigger close on t2
    await tester.tap(findLineIcon(RefractionIcons.close));
    await tester.pumpAndSettle();

    expect(closedTab, equals('t2'));
  });

  testWidgets('Tab stops at the open file, and the arrow keys open the next', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(const _Files()));
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_colorOf(tester, 'one'), colors.mutedForeground);
    expect(_colorOf(tester, 'two'), colors.foreground);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(_colorOf(tester, 'three'), colors.foreground);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_colorOf(tester, 'one'), colors.foreground);
  });

  testWidgets('Delete closes the file with the focus, which goes on to the '
      'open one', (tester) async {
    await tester.pumpWidget(buildTestApp(const _Files()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(find.text('two'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(
      _colorOf(tester, 'three'),
      RefractionThemeData.minimalLight().colors.foreground,
    );
  });

  testWidgets('Delete leaves a file that cannot be closed', (tester) async {
    final closed = <String>[];
    await tester.pumpWidget(
      buildTestApp(
        RefractionEditorTabs(
          tabs: const [EditorTabData(id: 't1', label: 'File 1')],
          activeId: 't1',
          onSelect: (_) {},
          onClose: closed.add,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    expect(closed, isEmpty);
  });

  testWidgets('with a mouse the close button shows under the pointer, in the '
      'place of the dot', (tester) async {
    await tester.pumpWidget(buildTestApp(const _Files()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(400, 400));
    await tester.pumpAndSettle();
    double shown(String label) => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.bySemanticsLabel('Close $label'),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    // The open file has unsaved changes: its dot is there.
    expect([shown('one'), shown('two'), shown('three')], [0, 0, 0]);
    final before = tester.getRect(find.text('two'));
    await mouse.moveTo(tester.getCenter(find.text('one')));
    await tester.pumpAndSettle();
    expect([shown('one'), shown('two'), shown('three')], [1, 0, 0]);
    expect(tester.getRect(find.text('two')), before);

    // Where the button is not to be seen, a finger opens the file.
    await tester.tapAt(tester.getCenter(find.bySemanticsLabel('Close three')));
    await tester.pumpAndSettle();
    expect(find.text('three'), findsOneWidget);
    expect(
      _colorOf(tester, 'three'),
      RefractionThemeData.minimalLight().colors.foreground,
    );
  });

  testWidgets('no tab moves when another is opened', (tester) async {
    await tester.pumpWidget(buildTestApp(const _Files()));
    List<Rect> places() => [
      for (final name in ['one', 'two', 'three'])
        tester.getRect(find.text(name)),
    ];
    final before = places();
    await tester.tap(find.text('two'));
    await tester.pumpAndSettle();
    expect(places(), before);
  });

  testWidgets('a screen reader hears tabs, unsaved changes and the close '
      'button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(const _Files()));
    expect(
      tester.getSemantics(find.bySemanticsLabel('one, unsaved changes')),
      isSemantics(
        role: SemanticsRole.tab,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('two')),
      isSemantics(
        role: SemanticsRole.tab,
        isSelected: false,
        hasTapAction: true,
      ),
    );
    final close = tester.getSemantics(find.bySemanticsLabel('Close two'));
    expect(close, isSemantics(isButton: true, hasTapAction: true));
    close.owner!.performAction(close.id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(find.text('two'), findsNothing);
    handle.dispose();
  });

  testWidgets('its own style wins over the theme, and the theme over the '
      'tokens', (tester) async {
    final light = RefractionThemeData.minimalLight();
    Future<(Color, double)> look(
      List<RefractionComponentStyle<dynamic>> themed, [
      RefractionEditorTabsStyle? own,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: light.copyWith(componentStyles: themed),
            child: Scaffold(
              body: Column(children: [_Files(style: own)]),
            ),
          ),
        ),
      );
      return (
        _colorOf(tester, 'two'),
        tester.getSize(find.byType(RefractionEditorTabs)).height,
      );
    }

    expect(await look(const []), (light.colors.mutedForeground, 36.0));
    const themed = <RefractionComponentStyle<dynamic>>[
      RefractionEditorTabsStyle(foreground: Color(0xFF112233), height: 40),
    ];
    expect(await look(themed), (const Color(0xFF112233), 40.0));
    expect(
      await look(
        themed,
        const RefractionEditorTabsStyle(foreground: Color(0xFF445566)),
      ),
      (const Color(0xFF445566), 40.0),
    );
  });

  expectReadableInEveryTheme('a bar of open files', () => const _Files());

  testWidgets('the line of the open tab runs along the top, or along the '
      'bottom with a negative width', (tester) async {
    Future<Rect> line([double? width]) async {
      await tester.pumpWidget(
        buildTestApp(
          _Files(
            style: RefractionEditorTabsStyle(
              selectedLineWidth: width,
              selectedLineColor: const Color(0xFF123456),
            ),
          ),
        ),
      );
      return tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == const Color(0xFF123456),
        ),
      );
    }

    final bar = await line().then(
      (_) => tester.getRect(find.byType(RefractionEditorTabs)),
    );
    final above = await line();
    expect([above.top, above.height], [bar.top, 2.0]);
    final below = await line(-3);
    expect([below.bottom, below.height], [bar.bottom, 3.0]);
  });

  testWidgets('the bar has a name for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        RefractionEditorTabs(
          semanticLabel: 'Open files',
          tabs: const [EditorTabData(id: 't1', label: 'File 1')],
          activeId: 't1',
          onSelect: (_) {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Open files')),
      isSemantics(role: SemanticsRole.tabBar, label: 'Open files'),
    );
    handle.dispose();
  });

  testWidgets('a tab takes the time its style says', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const _Files(
          style: RefractionEditorTabsStyle(duration: Duration(seconds: 3)),
        ),
      ),
    );
    expect(
      tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .map((widget) => widget.duration)
          .toSet(),
      {const Duration(seconds: 3)},
    );
  });

  testWidgets('it is as wide as its tabs where the room has no end', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const Align(
          alignment: Alignment.topLeft,
          child: Row(children: [_Files()]),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(RefractionEditorTabs)).width,
      lessThan(700),
    );
  });

  Future<void> pumpTabs(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(
          body: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  );

  testWidgets('An empty bar is as high as one with tabs', (tester) async {
    await pumpTabs(
      tester,
      RefractionEditorTabs(tabs: const [], activeId: '', onSelect: (_) {}),
    );
    expect(tester.getSize(find.byType(RefractionEditorTabs)).height, 36);
  });

  testWidgets('Two tabs of one id are both drawn', (tester) async {
    await pumpTabs(
      tester,
      RefractionEditorTabs(
        tabs: const [
          EditorTabData(id: 'a', label: 'first'),
          EditorTabData(id: 'a', label: 'second'),
        ],
        activeId: 'a',
        onSelect: (_) {},
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets('Up and down leave a row of tabs alone', (tester) async {
    await pumpTabs(tester, const _Files());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_colorOf(tester, 'two'), isNot(_colorOf(tester, 'one')));
  });

  testWidgets('A tab closed with Delete leaves a ring on the open one', (
    tester,
  ) async {
    await pumpTabs(tester, const _Files());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus!.context, isNotNull);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border != null &&
            (widget.decoration as BoxDecoration).color == null &&
            ((widget.decoration as BoxDecoration).border! as Border)
                    .top
                    .width ==
                RefractionThemeData.minimalLight().focusRingWidth,
      ),
      findsWidgets,
    );
  });

  testWidgets('Large text and a long name fit a narrow bar', (tester) async {
    await pumpTabs(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SizedBox(
          width: 320,
          child: RefractionEditorTabs(
            tabs: [
              EditorTabData(id: 'a', label: 'a_very_long_file_name_' * 4),
              const EditorTabData(id: 'b', label: 'b'),
            ],
            activeId: 'a',
            onSelect: (_) {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
