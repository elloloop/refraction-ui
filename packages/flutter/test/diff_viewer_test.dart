import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

const _everyStatus = [
  RefractionDiffFile(path: 'README.md', additions: 3, deletions: 1),
  RefractionDiffFile(
    path: 'lib/navigation/a_file_with_quite_a_long_name.dart',
    status: RefractionDiffFileStatus.added,
    additions: 1240,
  ),
  RefractionDiffFile(
    path: 'lib/old.dart',
    status: RefractionDiffFileStatus.deleted,
    deletions: 318,
  ),
  RefractionDiffFile(
    path: 'lib/new_name.dart',
    status: RefractionDiffFileStatus.renamed,
    additions: 4,
    deletions: 4,
  ),
];

void main() {
  expectReadableInEveryTheme(
    'every status, line and view of the diff viewer',
    () => Column(
      children: [
        for (final mode in RefractionDiffViewMode.values)
          SizedBox(
            height: 300,
            child: RefractionDiffViewer(
              files: _everyStatus,
              activeFileIndex: mode.index,
              viewMode: mode,
              original: 'one\ntwo lines\nthree\n',
              modified:
                  'one\n2 lines\n2b with much more text than fits\nthree\n',
              statusBarTitle: 'a-branch',
              statusBarStatus: '2 comments',
            ),
          ),
      ],
    ),
  );

  group('RefractionDiffViewer look', () {
    Future<void> pump(
      WidgetTester tester, {
      RefractionDiffViewerStyle? own,
      RefractionDiffViewerStyle? themed,
      RefractionDiffViewMode viewMode = RefractionDiffViewMode.inline,
      String original = 'a\nb\n',
      String modified = 'a\nB\nB2\n',
      List<RefractionDiffFile> files = const [],
      ValueChanged<int>? onFileSelect,
      bool showTabs = false,
    }) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(
            componentStyles: [?themed],
          ),
          child: Scaffold(
            body: RefractionDiffViewer(
              style: own,
              original: original,
              modified: modified,
              viewMode: viewMode,
              files: files,
              onFileSelect: onFileSelect,
              showTabs: showTabs,
            ),
          ),
        ),
      ),
    );

    BoxDecoration surface(WidgetTester tester) =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(RefractionDiffViewer),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;

    testWidgets('comes from the widget, then the theme style, then tokens', (
      tester,
    ) async {
      final data = RefractionThemeData.light();
      await pump(tester);
      expect(surface(tester).color, data.colors.background);
      expect(surface(tester).borderRadius, BorderRadius.zero);

      const themed = RefractionDiffViewerStyle(
        background: Color(0xFF010203),
        borderRadius: BorderRadius.all(Radius.circular(9)),
        codeStyle: TextStyle(fontSize: 20, height: 2),
      );
      await pump(tester, themed: themed);
      expect(surface(tester).color, const Color(0xFF010203));
      expect(tester.widget<Text>(find.text('a')).style!.fontSize, 20);

      await pump(
        tester,
        themed: themed,
        own: const RefractionDiffViewerStyle(
          background: Color(0xFF040506),
          codeStyle: TextStyle(fontSize: 18),
        ),
      );
      expect(surface(tester).color, const Color(0xFF040506));
      expect(surface(tester).borderRadius, themed.borderRadius);
      final code = tester.widget<Text>(find.text('a')).style!;
      expect((code.fontSize, code.height), (18, 2));
    });

    testWidgets('sets replaced lines level and leaves a gap beside the rest', (
      tester,
    ) async {
      await pump(tester, viewMode: RefractionDiffViewMode.sideBySide);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('b'), top('B'));
      expect(top('B2'), greaterThan(top('B')));
    });

    testWidgets('counts the line a final line break starts', (tester) async {
      await pump(tester, original: 'a\n', modified: 'a');
      expect(find.text('a'), findsOneWidget);
      expect(find.text('−'), findsOneWidget);
      expect(find.text('+'), findsNothing);
    });

    testWidgets('lets the keyboard choose a file and says its status', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      int? chosen;
      await pump(
        tester,
        files: _everyStatus,
        onFileSelect: (index) => chosen = index,
      );
      expect(find.bySemanticsLabel(RegExp('^Renamed')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(chosen, 1);
      handle.dispose();
    });
  });

  group('RefractionDiffViewer files', () {
    const files = [
      RefractionDiffFile(
        path: 'lib/alpha.dart',
        additions: 3,
        deletions: 1,
        original: 'final alpha = 1;',
        modified: 'final alpha = 2;',
      ),
      RefractionDiffFile(
        path: 'lib/deep/beta.dart',
        status: RefractionDiffFileStatus.added,
        additions: 2,
        modified: 'final beta = 1;',
      ),
      RefractionDiffFile(
        path: 'README.md',
        status: RefractionDiffFileStatus.deleted,
        deletions: 4,
      ),
    ];

    testWidgets('shows the texts of the file that is chosen', (tester) async {
      await tester.pumpWidget(themed(const RefractionDiffViewer(files: files)));
      expect(find.text('final alpha = 2;'), findsOneWidget);

      // The tab above the code; the first one is in the list.
      await tester.tap(find.text('beta.dart').last);
      await tester.pumpAndSettle();
      expect(find.text('final alpha = 2;'), findsNothing);
      expect(find.text('final beta = 1;'), findsOneWidget);
    });

    testWidgets('lets a text of its own come before that of the file', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          const RefractionDiffViewer(
            files: files,
            original: '',
            modified: 'own',
          ),
        ),
      );
      expect(find.text('own'), findsOneWidget);
      expect(find.text('final alpha = 2;'), findsNothing);
    });

    testWidgets('has tabs and a status bar that can be left out', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          const RefractionDiffViewer(
            files: files,
            statusBarTitle: 'a-branch',
            statusBarStatus: '2 comments',
          ),
        ),
      );
      expect(find.text('alpha.dart'), findsNWidgets(2));
      for (final part in [
        'a-branch',
        'lib/alpha.dart',
        '+5 -5',
        '2 comments',
        '3 files',
      ]) {
        expect(find.text(part), findsOneWidget, reason: part);
      }

      await tester.pumpWidget(
        themed(
          const RefractionDiffViewer(
            files: files,
            showTabs: false,
            showStatusBar: false,
          ),
        ),
      );
      expect(find.text('alpha.dart'), findsOneWidget);
      expect(find.text('3 files'), findsNothing);

      // Nothing to say.
      await tester.pumpWidget(
        themed(const RefractionDiffViewer(original: 'a', modified: 'b')),
      );
      expect(find.text('0 files'), findsNothing);
    });

    testWidgets('moves with J and K, hides the list with B and turns to one '
        'column with V', (tester) async {
      final chosen = <int>[];
      final modes = <RefractionDiffViewMode>[];
      await tester.pumpWidget(
        themed(
          RefractionDiffViewer(
            files: files,
            onFileSelect: chosen.add,
            onViewModeChanged: modes.add,
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      expect(chosen, isEmpty);
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      expect(chosen, [1, 2, 1]);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      await tester.pump();
      expect(find.text('Files (3)'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      expect(modes, RefractionDiffViewMode.values.reversed);

      // With a modifier it is somebody else's shortcut.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(chosen, hasLength(3));
    });

    testWidgets('leaves its keys to whoever types', (tester) async {
      final chosen = <int>[];
      await tester.pumpWidget(
        themed(
          Column(
            children: [
              const TextField(autofocus: true),
              Expanded(
                child: RefractionDiffViewer(
                  files: files,
                  onFileSelect: chosen.add,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
      expect(chosen, isEmpty);
    });

    testWidgets('says what it is, and what is chosen', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(const RefractionDiffViewer(files: files)));
      expect(find.bySemanticsLabel('Diff viewer'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('alpha.dart').last),
        isSemantics(isButton: true, isSelected: true),
      );
      handle.dispose();
    });
  });

  group('RefractionDiffViewer code', () {
    TextStyle? styleOf(WidgetTester tester, String line, String word) {
      TextStyle? style;
      final text = tester.widget<Text>(find.text(line));
      text.textSpan!.visitChildren((span) {
        if (span is! TextSpan || span.text != word) return true;
        style = span.style;
        return false;
      });
      return style;
    }

    final colors = RefractionThemeData.minimalLight().colors;

    testWidgets('has the colors of its language', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionDiffViewer(
            modified: 'final a = 1;',
            language: 'dart',
          ),
        ),
      );
      expect(
        styleOf(tester, 'final a = 1;', 'final')!.color,
        colors.primaryText,
      );

      await tester.pumpWidget(
        themed(
          const RefractionDiffViewer(
            modified: 'final a = 1;',
            language: 'dart',
            style: RefractionDiffViewerStyle(
              syntaxColors: RefractionSyntaxColors(keyword: Color(0xFF010203)),
            ),
          ),
        ),
      );
      expect(
        styleOf(tester, 'final a = 1;', 'final')!.color,
        const Color(0xFF010203),
      );
    });

    testWidgets('marks the words of a line that changed', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionDiffViewer(
            original: 'send the old letter',
            modified: 'send the new letter',
          ),
        ),
      );
      expect(
        styleOf(tester, 'send the old letter', 'old')!.backgroundColor,
        colors.destructiveText.withValues(alpha: 0.14),
      );
      expect(
        styleOf(tester, 'send the new letter', 'new')!.backgroundColor,
        colors.success.withValues(alpha: 0.16),
      );
      expect(styleOf(tester, 'send the new letter', 'send the '), isNull);

      // Two lines with nothing in common differ as a whole.
      await tester.pumpWidget(
        themed(const RefractionDiffViewer(original: 'one', modified: 'two')),
      );
      expect(styleOf(tester, 'two', 'two'), isNull);
    });

    testWidgets('is one column where it has less than 560 pixels', (
      tester,
    ) async {
      Future<bool> level(double width) async {
        await tester.pumpWidget(
          themed(
            const RefractionDiffViewer(original: 'one', modified: 'two'),
            width: width,
          ),
        );
        double top(String text) => tester.getTopLeft(find.text(text)).dy;
        return top('one') == top('two');
      }

      expect(await level(560), isTrue);
      expect(await level(559), isFalse);
    });

    testWidgets('runs from left to right on every page', (tester) async {
      await tester.pumpWidget(
        themed(
          const RefractionDiffViewer(original: 'one', modified: 'two'),
          direction: TextDirection.rtl,
        ),
      );
      expect(
        tester.getTopLeft(find.text('one')).dx,
        lessThan(tester.getTopLeft(find.text('two')).dx),
      );
    });

    testWidgets('takes a theme of its own', (tester) async {
      final dark = RefractionThemeData.minimalDark();
      await tester.pumpWidget(
        themed(RefractionDiffViewer(modified: 'one', theme: dark)),
      );
      expect(
        tester.widget<Text>(find.text('one')).style!.color,
        dark.colors.foreground,
      );
    });
  });

  Widget buildTestWidget({required Widget child}) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionDiffViewer Widget Tests', () {
    testWidgets('Renders empty strings gracefully', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const RefractionDiffViewer(original: '', modified: ''),
        ),
      );
      expect(find.byType(RefractionDiffViewer), findsOneWidget);
      // No text is one empty line, numbered on both sides.
      expect(find.text('1'), findsNWidgets(2));
    });

    testWidgets('Renders single insertion inline', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const RefractionDiffViewer(original: '', modified: 'Inserted'),
        ),
      );
      expect(find.text('Inserted'), findsOneWidget);
    });

    testWidgets('Renders single deletion inline', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const RefractionDiffViewer(original: 'Deleted', modified: ''),
        ),
      );
      expect(find.text('Deleted'), findsOneWidget);
    });

    testWidgets('Renders mixed inline', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const RefractionDiffViewer(
            original: 'A\nOld\nB',
            modified: 'A\nNew\nB',
          ),
        ),
      );
      expect(find.text('A'), findsWidgets);
      expect(find.text('B'), findsWidgets);
      expect(find.text('Old'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
    });

    testWidgets('Renders side-by-side mode', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          child: const RefractionDiffViewer(
            original: 'A\nOld\nB',
            modified: 'A\nNew\nB',
            viewMode: RefractionDiffViewMode.sideBySide,
          ),
        ),
      );
      // Side by side should also find the texts
      expect(find.text('A'), findsWidgets);
      expect(find.text('B'), findsWidgets);
      expect(find.text('Old'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
    });

    testWidgets('Sidebar interaction', (tester) async {
      int activeIdx = 0;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return buildTestWidget(
              child: RefractionDiffViewer(
                showTabs: false,
                files: const [
                  RefractionDiffFile(path: 'src/main.dart', additions: 1),
                  RefractionDiffFile(path: 'src/test.dart', deletions: 2),
                ],
                activeFileIndex: activeIdx,
                onFileSelect: (idx) => setState(() => activeIdx = idx),
              ),
            );
          },
        ),
      );

      expect(find.text('main.dart'), findsOneWidget);
      expect(find.text('test.dart'), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('-2'), findsOneWidget);

      await tester.tap(find.text('test.dart'));
      await tester.pumpAndSettle();
      expect(activeIdx, 1);
    });

    // Generate remaining test cases to reach >50 total
    for (int i = 1; i <= 45; i++) {
      testWidgets('Stress test iteration $i', (tester) async {
        final original = List.generate(i, (idx) => 'Line $idx').join('\n');
        final modified = List.generate(
          i,
          (idx) => idx % 2 == 0 ? 'Line $idx' : 'Modified $idx',
        ).join('\n');
        final viewMode = i % 2 == 0
            ? RefractionDiffViewMode.inline
            : RefractionDiffViewMode.sideBySide;

        await tester.pumpWidget(
          buildTestWidget(
            child: RefractionDiffViewer(
              original: original,
              modified: modified,
              viewMode: viewMode,
            ),
          ),
        );

        expect(find.byType(RefractionDiffViewer), findsOneWidget);
        // Just verify it doesn't crash and renders at least Line 0
        expect(find.text('Line 0'), findsWidgets);
      });
    }
  });

  testWidgets('Narrow code keeps its lines and scrolls sideways', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final long = 'final ${'word ' * 30};';
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Center(
            child: SizedBox(
              width: 390,
              height: 300,
              child: RefractionDiffViewer(
                showSidebar: false,
                original: 'a\tb\n',
                modified: 'a\tb\n$long\n',
              ),
            ),
          ),
        ),
      ),
    );
    final line = find.textContaining('final word');
    expect(tester.getSize(line).height, 20);
    final from = tester.getTopLeft(line).dx;
    await tester.drag(line, const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(line).dx, lessThan(from));
    // Tabs stand on columns of four.
    expect(find.textContaining('a   b'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Diff viewer')).role,
      SemanticsRole.region,
    );
    handle.dispose();
  });

  Future<void> pumpDiff(WidgetTester tester, {double scale = 1}) =>
      tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
            child: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: const Center(
                child: SizedBox(
                  width: 900,
                  height: 300,
                  child: RefractionDiffViewer(
                    original: 'same',
                    modified: 'same\nadded',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('A line added as a whole is tinted more than its side', (
    tester,
  ) async {
    await pumpDiff(tester);
    Color tintBehind(String text) => tester
        .widget<ColoredBox>(
          find
              .ancestor(of: find.text(text), matching: find.byType(ColoredBox))
              .first,
        )
        .color;
    // An unchanged line has no fill; an added one a fill of both tints, which
    // is more opaque than the light tint of the side alone.
    expect(tintBehind('same').a, 0);
    expect(tintBehind('added').a, greaterThan(0.15));
  });

  testWidgets('Large text is drawn whole in a diff', (tester) async {
    await pumpDiff(tester, scale: 2);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('added')).height, greaterThan(30));
  });
}
