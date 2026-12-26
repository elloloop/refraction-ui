import 'package:flutter/material.dart';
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
}
