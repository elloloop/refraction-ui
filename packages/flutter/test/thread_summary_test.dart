import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';
import 'theme_sweep.dart';

void main() {
  final node = find.descendant(
    of: find.byType(RefractionThreadSummary),
    matching: find.byType(MergeSemantics),
  );

  const people = [
    RefractionThreadParticipant(name: 'Ada Lovelace'),
    RefractionThreadParticipant(name: 'Alan Mathison Turing'),
    RefractionThreadParticipant(name: ' Grace '),
    RefractionThreadParticipant(name: 'Joan Clarke'),
  ];

  testWidgets('is one button with one name', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      themed(
        RefractionThreadSummary(
          label: '12 replies',
          detail: 'Last reply 2 hours ago',
          participants: people,
          onPressed: () => opened++,
        ),
      ),
    );
    await tester.tap(find.text('Last reply 2 hours ago'));
    expect(opened, 1);
    expect(
      tester.getSemantics(node),
      isSemantics(
        label: '12 replies, Last reply 2 hours ago',
        isButton: true,
        hasTapAction: true,
      ),
    );
  });

  testWidgets('says the name it is given, and leaves blank parts out', (
    tester,
  ) async {
    Future<String> name(String? detail, String? semanticLabel) async {
      await tester.pumpWidget(
        themed(
          RefractionThreadSummary(
            label: '2 replies',
            detail: detail,
            semanticLabel: semanticLabel,
            onPressed: () {},
          ),
        ),
      );
      return tester.getSemantics(node).label;
    }

    expect(await name(' ', null), '2 replies');
    expect(await name('now', 'Open the thread'), 'Open the thread');
    expect(await name('now', '  '), '2 replies, now');
  });

  testWidgets('draws the first people, from the start of the line', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themed(
          RefractionThreadSummary(
            label: '4 replies',
            participants: people,
            onPressed: () {},
          ),
          direction: direction,
        ),
      );
      expect(find.byType(RefractionAvatar), findsNWidgets(3));
      final (ada, alan) = (
        tester.getCenter(find.text('AL')).dx,
        tester.getCenter(find.text('AT')).dx,
      );
      expect(find.text('G'), findsOneWidget);
      expect(alan - ada, direction == TextDirection.ltr ? 22 : -22);
    }
  });

  testWidgets('draws no people when it may not', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionThreadSummary(
          label: '4 replies',
          participants: people,
          maxAvatars: 0,
          onPressed: () {},
        ),
      ),
    );
    expect(find.byType(RefractionAvatar), findsNothing);
  });

  testWidgets('shows the focus, and is underlined under the pointer', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(RefractionThreadSummary(label: '1 reply', onPressed: () {})),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      tester
          .widgetList<Container>(find.byType(Container))
          .map((box) => box.foregroundDecoration)
          .whereType<BoxDecoration>()
          .single
          .border,
      isNotNull,
      reason: 'the focus ring',
    );
    await hover(tester, find.text('1 reply'));
    expect(
      tester.widget<Text>(find.text('1 reply')).style!.decoration,
      TextDecoration.underline,
    );
  });

  testWidgets('is disabled without a press', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionThreadSummary(label: '1 reply', onPressed: null)),
    );
    expect(
      tester.getSemantics(node),
      isSemantics(isButton: true, isEnabled: false, hasTapAction: false),
    );
  });

  testWidgets('the detail moves to a second line in a narrow pane', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionThreadSummary(
          label: '12 replies',
          detail: 'Last reply 2 hours ago',
          participants: people,
          onPressed: () {},
        ),
        width: 220,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Last reply 2 hours ago')).dy,
      greaterThan(tester.getTopLeft(find.text('12 replies')).dy),
    );
  });

  expectReadableInEveryTheme(
    'a line that opens a thread',
    () => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        children: [
          RefractionThreadSummary(
            label: '12 replies',
            detail: 'Last reply 2 hours ago',
            participants: people,
            onPressed: () {},
          ),
          RefractionThreadSummary(label: '1 reply', onPressed: () {}),
        ],
      ),
    ),
  );

  testWidgets('its own style wins over the one of the theme, field by field', (
    tester,
  ) async {
    const brand = Color(0xFF112233);
    const own = Color(0xFF445566);
    Future<void> show([RefractionThreadSummaryStyle? style]) =>
        tester.pumpWidget(
          themed(
            RefractionThreadSummary(
              label: '2 replies',
              detail: 'now',
              onPressed: () {},
              style: style,
            ),
            theme: RefractionThemeData.light().copyWith(
              componentStyles: const [
                RefractionThreadSummaryStyle(
                  foreground: brand,
                  minHeight: 50,
                  detailStyle: TextStyle(color: brand),
                ),
              ],
            ),
          ),
        );
    Color? color(String text) =>
        tester.widget<Text>(find.text(text)).style!.color;
    double height() =>
        tester.getSize(find.byType(RefractionThreadSummary)).height;

    await show();
    expect(color('2 replies'), brand);
    expect(color('now'), brand);
    expect(height(), 50);

    await show(const RefractionThreadSummaryStyle(foreground: own));
    expect(color('2 replies'), own);
    expect(color('now'), brand);
    expect(height(), 50);
  });

  testWidgets('its style says how fast it changes and how it is dimmed', (
    tester,
  ) async {
    const duration = Duration(milliseconds: 40);
    await tester.pumpWidget(
      themed(
        const RefractionThreadSummary(
          label: '1 reply',
          onPressed: null,
          style: RefractionThreadSummaryStyle(
            duration: duration,
            disabledOpacity: 0.3,
          ),
        ),
      ),
    );
    final line = find.byType(RefractionThreadSummary);
    Finder part(Type type) =>
        find.descendant(of: line, matching: find.byType(type));
    expect(
      tester.widget<AnimatedContainer>(part(AnimatedContainer)).duration,
      duration,
    );
    expect(tester.widget<Opacity>(part(Opacity)).opacity, 0.3);
  });

  testWidgets('larger faces lie further over each other', (tester) async {
    Future<double> step(double size) async {
      await tester.pumpWidget(
        themed(
          RefractionThreadSummary(
            label: '2 replies',
            participants: const [
              RefractionThreadParticipant(name: 'Ada'),
              RefractionThreadParticipant(name: 'Ben'),
            ],
            style: RefractionThreadSummaryStyle(avatarSize: size),
            onPressed: () {},
          ),
        ),
      );
      final faces = find.byType(RefractionAvatar);
      return tester.getTopLeft(faces.at(1)).dx -
          tester.getTopLeft(faces.at(0)).dx;
    }

    expect(await step(24), 22);
    expect(await step(32), 28);
  });

  testWidgets('its words take lines of 16', (tester) async {
    await tester.pumpWidget(
      themed(RefractionThreadSummary(label: '2 replies', onPressed: () {})),
    );
    expect(tester.getSize(find.text('2 replies')).height, 16);
  });

  testWidgets('fits a narrow place, right to left, with large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        direction: TextDirection.rtl,
        width: 320,
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SingleChildScrollView(
            child: RefractionThreadSummary(
              label: 'Antidisestablishmentarianism' * 3,
              detail: 'Last reply 2 hours ago',
              participants: people,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
