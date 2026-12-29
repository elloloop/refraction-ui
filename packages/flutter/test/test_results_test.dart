import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionTestResults renders summary and rows correctly', (
    WidgetTester tester,
  ) async {
    final results = [
      const TestResultData(
        id: '1',
        name: 'Test Pass',
        status: TestStatus.pass,
        durationMs: 5,
      ),
      const TestResultData(
        id: '2',
        name: 'Test Fail',
        status: TestStatus.fail,
        durationMs: 15,
        expected: 'Expected Output',
        actual: 'Actual Output',
        message: 'Stacktrace info',
      ),
      const TestResultData(
        id: '3',
        name: 'Test Skip',
        status: TestStatus.skip,
        message: 'Skipped for now',
      ),
    ];

    await tester.pumpWidget(
      buildTestApp(RefractionTestResults(results: results)),
    );

    // Summary text
    expect(find.text('1/3 passed · 1 failed · 1 skipped'), findsOneWidget);

    // Rows
    expect(find.text('Test Pass'), findsOneWidget);
    expect(find.text('Test Fail'), findsOneWidget);
    expect(find.text('Test Skip'), findsOneWidget);

    // Badges
    expect(find.text('PASS'), findsOneWidget);
    expect(find.text('FAIL'), findsOneWidget);
    expect(find.text('SKIP'), findsOneWidget);

    // Error details inside RichText
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Expected Output'),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Actual Output'),
      ),
      findsOneWidget,
    );

    expect(find.text('Stacktrace info'), findsOneWidget);
    expect(find.text('Skipped for now'), findsOneWidget);
  });

  const every = [
    TestResultData(
      id: '1',
      name: 'adds numbers',
      status: TestStatus.pass,
      durationMs: 5,
    ),
    TestResultData(
      id: '2',
      name: 'keeps the order of the keys when it writes a nested object',
      status: TestStatus.fail,
      durationMs: 15,
      expected: '{"id": 1}',
      actual: '{"id": 2}',
      message: 'The values differ',
    ),
    TestResultData(
      id: '3',
      name: 'rounds halves',
      status: TestStatus.skip,
      message: 'Skipped for now',
    ),
  ];

  testWidgets('names line up, whatever the status', (tester) async {
    await tester.pumpWidget(
      buildTestApp(const RefractionTestResults(results: every)),
    );
    final lefts = {
      for (final result in every) tester.getRect(find.text(result.name)).left,
    };
    expect(lefts, hasLength(1));
  });

  testWidgets('a long name wraps on a phone', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: 240,
              child: RefractionTestResults(results: every),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final short = tester.getSize(find.text(every[0].name)).height;
    final long = tester.getSize(find.text(every[1].name)).height;
    expect(long, greaterThan(short));
  });

  testWidgets('shows the actual value without an expected one', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionTestResults(
          results: [
            TestResultData(
              id: '1',
              name: 'parses',
              status: TestStatus.fail,
              actual: 'null',
            ),
          ],
        ),
      ),
    );
    expect(find.text('actual'), findsOneWidget);
    expect(find.text('null'), findsOneWidget);
    expect(find.text('expected'), findsNothing);
  });

  testWidgets('draws nothing without results', (tester) async {
    await tester.pumpWidget(
      buildTestApp(const Center(child: RefractionTestResults(results: []))),
    );
    expect(tester.getSize(find.byType(RefractionTestResults)), Size.zero);
  });

  testWidgets('style beats the theme, which beats the tokens', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final data = RefractionThemeData.minimalLight();
    Future<void> show(
      RefractionTestResultsStyle? style, {
      List<RefractionComponentStyle> componentStyles = const [],
    }) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data.copyWith(componentStyles: componentStyles),
          child: Scaffold(
            body: RefractionTestResults(results: every, style: style),
          ),
        ),
      ),
    );
    TextStyle of(String text) => tester.widget<Text>(find.text(text)).style!;
    const summary = '1/3 passed · 1 failed · 1 skipped';

    await show(null);
    expect(of(summary).color, data.colors.destructiveText);
    expect(of('adds numbers').color, data.colors.foreground);
    expect(of('{"id": 1}').color, data.colors.successText);

    const styles = [
      RefractionTestResultsStyle(
        failureColor: themed,
        nameStyle: TextStyle(color: themed, fontSize: 17),
      ),
    ];
    await show(null, componentStyles: styles);
    expect(of(summary).color, themed);
    expect(of('{"id": 2}').color, themed);

    await show(
      const RefractionTestResultsStyle(nameStyle: TextStyle(color: own)),
      componentStyles: styles,
    );
    expect(of(summary).color, themed);
    expect(of('adds numbers').color, own);
    expect(of('adds numbers').fontSize, 17);
  });

  testWidgets('each part takes a look of its own', (tester) async {
    const row = Color(0xFF010203);
    const badge = Color(0xFF020304);
    const fill = Color(0xFF030405);
    const line = Color(0xFF040506);
    const words = Color(0xFF050607);
    const expected = Color(0xFF060708);
    const actual = Color(0xFF070809);
    await tester.pumpWidget(
      buildTestApp(
        const RefractionTestResults(
          results: every,
          style: RefractionTestResultsStyle(
            failureColor: Color(0xFFAA0000),
            borderWidth: 3,
            rowPassBackground: row,
            badgePassForeground: badge,
            summaryFailBackground: fill,
            summaryFailBorderColor: line,
            summaryFailForeground: words,
            expectedForeground: expected,
            actualForeground: actual,
          ),
        ),
      ),
    );
    TextStyle of(String text) => tester.widget<Text>(find.text(text)).style!;
    final summary = find.text('1/3 passed · 1 failed · 1 skipped');
    final bar =
        tester
                .widget<Container>(
                  find
                      .ancestor(of: summary, matching: find.byType(Container))
                      .first,
                )
                .decoration!
            as BoxDecoration;
    expect(bar.color, fill);
    expect(bar.border!.top, const BorderSide(color: line, width: 3));
    expect(tester.widget<Text>(summary).style!.color, words);
    expect(of('{"id": 1}').color, expected);
    expect(of('{"id": 2}').color, actual);
    expect(
      tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: find.text('adds numbers'),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => (box.decoration as BoxDecoration).color),
      contains(row),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('PASS'))).style.color,
      badge,
    );
  });

  testWidgets('the words before the values are quiet, and it is a list', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(const RefractionTestResults(results: every)),
    );
    final colors = RefractionThemeData.minimalLight().colors;
    final word = tester.widget<Text>(find.text('expected')).style!;
    expect(word.color, colors.mutedForeground);
    expect(word.height, 1.625);
    expect(
      tester.getRect(find.text('{"id": 1}')).left -
          tester.getRect(find.text('expected')).right,
      12,
    );
    expect(
      tester.getSemantics(find.text('adds numbers')),
      isSemantics(role: SemanticsRole.listItem),
    );
    handle.dispose();
  });

  expectReadableInEveryTheme(
    'results of every status',
    () => Column(
      children: [
        const RefractionTestResults(results: every),
        RefractionTestResults(results: [every.first]),
        RefractionTestResults(results: [every.first, every.last]),
      ],
    ),
  );

  testWidgets('a status is read as a word, and a duration may be a fraction', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const RefractionTestResults(
          results: [
            TestResultData(
              id: '1',
              name: 'quick',
              status: TestStatus.pass,
              durationMs: 2.5,
            ),
            TestResultData(
              id: '2',
              name: 'whole',
              status: TestStatus.pass,
              durationMs: 3.0,
            ),
          ],
        ),
      ),
    );
    expect(find.text('2.5 ms'), findsOneWidget);
    expect(find.text('3 ms'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'\bpass\b')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp(r'\bPASS\b')), findsNothing);
    semantics.dispose();
  });

  testWidgets('a message has a node of its own, and words can be selected', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        const RefractionTestResults(
          results: [
            TestResultData(
              id: '1',
              name: 'broken',
              status: TestStatus.fail,
              expected: 'a',
              actual: 'b',
              message: 'why it broke',
            ),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('why it broke'), findsOneWidget);
    expect(find.byType(SelectionArea), findsOneWidget);
    semantics.dispose();
  });
}
