import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  final data = RefractionThemeData.minimalLight();

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    List<RefractionComponentStyle> componentStyles = const [],
  }) => tester.pumpWidget(
    MaterialApp(
      home: RefractionTheme(
        data: data.copyWith(componentStyles: componentStyles),
        child: Scaffold(body: child),
      ),
    ),
  );

  LinearProgressIndicator bar(WidgetTester tester) =>
      tester.widget(find.byType(LinearProgressIndicator));
  CircularProgressIndicator circle(WidgetTester tester) =>
      tester.widget(find.byType(CircularProgressIndicator));

  testWidgets('a bar has its label above it, a circle below it', (
    tester,
  ) async {
    await show(
      tester,
      const RefractionProgressDisplay(value: 0.6, label: 'Uploading'),
    );
    expect(bar(tester).value, 0.6);
    expect(
      tester.getBottomLeft(find.text('Uploading')).dy,
      lessThan(tester.getTopLeft(find.byType(LinearProgressIndicator)).dy),
    );

    await show(
      tester,
      const RefractionProgressDisplay(
        value: 0.45,
        label: 'Processing',
        type: ProgressDisplayType.circular,
      ),
    );
    expect(circle(tester).value, 0.45);
    expect(
      tester.getTopLeft(find.text('Processing')).dy,
      greaterThan(
        tester.getBottomLeft(find.byType(CircularProgressIndicator)).dy,
      ),
    );
  });

  testWidgets('a value out of range is drawn as empty or full', (tester) async {
    for (final (value, drawn) in [(-1.0, 0.0), (3.0, 1.0), (double.nan, 0.0)]) {
      await show(
        tester,
        RefractionProgressDisplay(key: ValueKey('$value'), value: value),
      );
      expect(bar(tester).value, drawn);
    }
  });

  testWidgets('an empty circle has no dot', (tester) async {
    await show(
      tester,
      const RefractionProgressDisplay(
        value: 0,
        type: ProgressDisplayType.circular,
      ),
    );
    expect(circle(tester).strokeCap, StrokeCap.butt);
  });

  testWidgets('a new value is reached in motion, unless motion is off', (
    tester,
  ) async {
    await show(tester, const RefractionProgressDisplay(value: 0));
    await show(tester, const RefractionProgressDisplay(value: 1));
    await tester.pump(data.motionDuration ~/ 2);
    expect(bar(tester).value, allOf(greaterThan(0), lessThan(1)));
    await tester.pumpAndSettle();
    expect(bar(tester).value, 1);

    Widget still(double value) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: RefractionProgressDisplay(value: value),
    );
    await show(tester, still(0));
    await show(tester, still(1));
    await tester.pump();
    expect(bar(tester).value, 1);
  });

  testWidgets('the label and the progress are read as one', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const RefractionProgressDisplay(value: 0.6, label: 'Uploading'),
    );
    expect(
      tester.getSemantics(find.byType(RefractionProgressDisplay)),
      isSemantics(label: 'Uploading', value: '60%'),
    );
    semantics.dispose();
  });

  testWidgets('a parameter beats the style, then the theme, then the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    const themedStyles = [
      RefractionProgressDisplayStyle(
        color: themed,
        trackColor: themed,
        height: 3,
        labelStyle: TextStyle(color: themed),
      ),
    ];
    TextStyle label() => tester.widget<Text>(find.text('Upload')).style!;

    await show(
      tester,
      const RefractionProgressDisplay(value: 0.5, label: 'Upload'),
    );
    expect(bar(tester).valueColor!.value, data.colors.primary);
    expect(bar(tester).minHeight, 8);
    expect(label().color, data.colors.foreground);

    await show(
      tester,
      const RefractionProgressDisplay(value: 0.5, label: 'Upload'),
      componentStyles: themedStyles,
    );
    expect(bar(tester).valueColor!.value, themed);
    expect(bar(tester).minHeight, 3);
    expect(label().color, themed);

    await show(
      tester,
      const RefractionProgressDisplay(
        value: 0.5,
        label: 'Upload',
        style: RefractionProgressDisplayStyle(
          color: own,
          labelStyle: TextStyle(fontSize: 20),
        ),
      ),
      componentStyles: themedStyles,
    );
    expect(bar(tester).valueColor!.value, own);
    expect(bar(tester).backgroundColor, themed);
    expect(label().color, themed);
    expect(label().fontSize, 20);

    await show(
      tester,
      const RefractionProgressDisplay(
        value: 0.5,
        color: Colors.green,
        style: RefractionProgressDisplayStyle(color: own),
      ),
      componentStyles: themedStyles,
    );
    expect(bar(tester).valueColor!.value, Colors.green);
  });

  expectReadableInEveryTheme(
    'progress in each shape',
    () => const Column(
      children: [
        RefractionProgressDisplay(value: 0.6, label: 'Uploading'),
        RefractionProgressDisplay(value: 0),
        RefractionProgressDisplay(
          value: 0.45,
          label: 'Processing',
          type: ProgressDisplayType.circular,
        ),
      ],
    ),
  );
}
