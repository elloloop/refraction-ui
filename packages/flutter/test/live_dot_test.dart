import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  final theme = RefractionThemeData.minimalLight();

  Widget app(Widget child, {bool reduceMotion = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: RefractionTheme(
        data: theme,
        child: Center(child: child),
      ),
    ),
  );

  final opacity = find.descendant(
    of: find.byType(RefractionLiveDot),
    matching: find.byType(Opacity),
  );

  double haloOpacity(WidgetTester tester) =>
      tester.widget<Opacity>(opacity).opacity;

  List<Color?> fills(WidgetTester tester) => tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(RefractionLiveDot),
          matching: find.byType(DecoratedBox),
        ),
      )
      .map((box) => (box.decoration as BoxDecoration).color)
      .toList();

  testWidgets('breathes while live and rests at the end of each breath', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionLiveDot()));
    expect(haloOpacity(tester), 0.75);

    await tester.pump(const Duration(milliseconds: 200));
    expect(haloOpacity(tester), inExclusiveRange(0, 0.75));

    await tester.pump(const Duration(milliseconds: 700));
    expect(haloOpacity(tester), 0);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('keeps its size and theme colour', (tester) async {
    await tester.pumpWidget(app(const RefractionLiveDot()));
    expect(tester.getSize(find.byType(RefractionLiveDot)), const Size(8, 8));
    expect(fills(tester), everyElement(theme.colors.success));

    await tester.pumpWidget(
      app(RefractionLiveDot(size: 14, color: theme.colors.destructive)),
    );
    expect(tester.getSize(find.byType(RefractionLiveDot)), const Size(14, 14));
    expect(fills(tester), everyElement(theme.colors.destructive));
  });

  testWidgets('is a plain, still dot when not live, and starts again', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionLiveDot()));
    await tester.pumpWidget(app(const RefractionLiveDot(live: false)));
    await tester.pump();
    expect(opacity, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(app(const RefractionLiveDot()));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('holds its halo still under reduced motion', (tester) async {
    await tester.pumpWidget(app(const RefractionLiveDot()));
    await tester.pumpWidget(app(const RefractionLiveDot(), reduceMotion: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(haloOpacity(tester), 0.4);
  });

  testWidgets('has a name only when it is given one', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(const RefractionLiveDot(label: 'Recording')));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Recording')),
      isSemantics(label: 'Recording', isImage: true),
    );

    await tester.pumpWidget(app(const RefractionLiveDot(label: '  ')));
    expect(
      find.descendant(
        of: find.byType(RefractionLiveDot),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
