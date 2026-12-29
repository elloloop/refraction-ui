import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget card(
    RefractionStepStatus status, {
    String? statusLabel,
    String? liveHint,
    bool supportsAnnounce = true,
    bool reducedMotion = true,
  }) => themed(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          supportsAnnounce: supportsAnnounce,
          disableAnimations: reducedMotion,
        ),
        child: RefractionStepCard(
          title: 'Microphone',
          status: status,
          statusLabel: statusLabel,
          liveHint: liveHint,
        ),
      ),
    ),
  );

  group('the status', () {
    testWidgets('is words and an icon', (tester) async {
      final icons = <RefractionIconShape>{};
      for (final status in RefractionStepStatus.values) {
        await tester.pumpWidget(card(status));
        expect(find.text(status.defaultLabel), findsOneWidget);
        icons.add(
          tester.widget<RefractionIcon>(find.byType(RefractionIcon)).shape,
        );
      }
      expect(icons, hasLength(RefractionStepStatus.values.length));
    });

    testWidgets('can have words of its own', (tester) async {
      await tester.pumpWidget(
        card(RefractionStepStatus.granted, statusLabel: 'Allowed'),
      );
      expect(find.text('Allowed'), findsOneWidget);
      await tester.pumpWidget(
        card(RefractionStepStatus.granted, statusLabel: ' '),
      );
      expect(find.text('Granted'), findsOneWidget);
    });

    testWidgets('is said when it changes, and only then', (tester) async {
      const hint = 'Turn it on in System Settings';
      await tester.pumpWidget(card(RefractionStepStatus.needed));
      expect(tester.takeAnnouncements(), isEmpty);

      await tester.pumpWidget(
        card(RefractionStepStatus.checking, liveHint: hint),
      );
      expect(
        tester.takeAnnouncements().single.message,
        'Microphone: Checking…. $hint',
      );
      expect(find.text(hint), findsOneWidget);

      await tester.pumpWidget(
        card(RefractionStepStatus.checking, liveHint: 'Still waiting'),
      );
      expect(tester.takeAnnouncements(), isEmpty);

      await tester.pumpWidget(
        card(RefractionStepStatus.granted, liveHint: hint),
      );
      expect(tester.takeAnnouncements().single.message, 'Microphone: Granted');
      expect(find.text(hint), findsNothing);
    });

    testWidgets('is a live region where nothing can be announced', (
      tester,
    ) async {
      await tester.pumpWidget(
        card(RefractionStepStatus.needed, supportsAnnounce: false),
      );
      await tester.pumpWidget(
        card(RefractionStepStatus.granted, supportsAnnounce: false),
      );
      expect(tester.takeAnnouncements(), isEmpty);
      expect(
        tester.getSemantics(find.text('Granted')),
        isSemantics(label: 'Microphone: Granted', isLiveRegion: true),
      );
    });

    testWidgets('new words under the same status are what the region says', (
      tester,
    ) async {
      await tester.pumpWidget(
        card(RefractionStepStatus.needed, supportsAnnounce: false),
      );
      await tester.pumpWidget(
        card(RefractionStepStatus.granted, supportsAnnounce: false),
      );
      await tester.pumpWidget(
        card(
          RefractionStepStatus.granted,
          statusLabel: 'Allowed',
          supportsAnnounce: false,
        ),
      );
      expect(
        tester.getSemantics(find.text('Allowed')),
        isSemantics(label: 'Allowed', isLiveRegion: true),
      );
    });

    testWidgets('turns while checking, unless motion is reduced', (
      tester,
    ) async {
      double turns() => tester
          .widget<RotationTransition>(
            find.descendant(
              of: find.byType(RefractionStepCard),
              matching: find.byType(RotationTransition),
            ),
          )
          .turns
          .value;
      await tester.pumpWidget(
        card(RefractionStepStatus.checking, reducedMotion: false),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(turns(), moreOrLessEquals(0.25));
      await tester.pumpWidget(card(RefractionStepStatus.checking));
      expect(turns(), 0);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  Widget full({
    bool expanded = true,
    List<String> tips = const ['Restart the app.', 'Ask your **admin**.'],
    VoidCallback? onAction,
  }) => themed(
    SingleChildScrollView(
      child: RefractionStepCard(
        icon: const Icon(Icons.mic_none),
        title: 'Microphone',
        reason: 'So that others can hear you.',
        status: RefractionStepStatus.needed,
        instructions: const ['Open **Settings**.', ' ', 'Press {key}.'],
        instructionsTitle: 'On your Mac',
        inline: const {'key': Text('Esc')},
        actionLabel: 'Open settings',
        onAction: onAction,
        troubleshooting: tips,
        expanded: expanded,
      ),
    ),
    width: 420,
  );

  testWidgets('shows what to do, one action and tips on request', (
    tester,
  ) async {
    var actions = 0;
    await tester.pumpWidget(full(onAction: () => actions++));
    expect(find.text('1.'), findsOneWidget);
    expect(find.text('2.'), findsOneWidget);
    expect(find.text('3.'), findsNothing, reason: 'a blank step');
    expect(find.text('Esc'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    expect(actions, 1);

    final trouble = find.ancestor(
      of: find.text('Having trouble?'),
      matching: find.byType(MergeSemantics),
    );
    expect(find.text('•'), findsNothing);
    expect(
      tester.getSemantics(trouble),
      isSemantics(
        label: 'Having trouble?',
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
      ),
    );
    await hover(tester, find.text('Having trouble?'));
    await tester.tap(find.text('Having trouble?'));
    await tester.pumpAndSettle();
    expect(find.text('•'), findsNWidgets(2));
    expect(tester.getSemantics(trouble), isSemantics(isExpanded: true));
    await tester.tap(find.text('Having trouble?'));
    await tester.pumpAndSettle();
    expect(find.text('•'), findsNothing);
  });

  testWidgets('the tips open by the keyboard; one tip has no bullet', (
    tester,
  ) async {
    await tester.pumpWidget(full(tips: ['Restart the app.', '']));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Restart the app.', findRichText: true), findsOneWidget);
    expect(find.text('•'), findsNothing);
  });

  testWidgets('shows only its head when it is not expanded', (tester) async {
    await tester.pumpWidget(full(expanded: false));
    expect(find.text('So that others can hear you.'), findsOneWidget);
    expect(find.byType(RefractionInstructionList), findsNothing);
    expect(find.text('Open settings'), findsNothing);
    expect(find.text('Having trouble?'), findsNothing);
  });

  testWidgets('fits in a narrow pane with large text', (tester) async {
    await tester.pumpWidget(
      themed(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SingleChildScrollView(
            child: RefractionStepCard(
              icon: const Icon(Icons.mic_none),
              title: 'Screen recording',
              reason: 'So that others can see your screen.',
              instructions: const ['Open **System Settings**.'],
              actionLabel: 'Open settings',
              onAction: () {},
              troubleshooting: const ['Restart the app.'],
            ),
          ),
        ),
        width: 320,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a list of instructions is a named list', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionInstructionList(
          title: 'On your Mac',
          steps: ['Open it.', 'Close it.'],
        ),
      ),
    );
    final list = find.semantics.byPredicate(
      (node) => node.role == SemanticsRole.list,
    );
    expect(list, isSemantics(label: 'On your Mac'));
    final items = find.semantics.byPredicate(
      (node) => node.role == SemanticsRole.listItem,
    );
    expect(items.evaluate().map((node) => node.label), [
      '1.\nOpen it.',
      '2.\nClose it.',
    ]);
  });

  testWidgets('a list without steps draws nothing', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionInstructionList(title: 'Title', steps: [' '])),
    );
    expect(find.text('Title'), findsNothing);
  });

  expectReadableInEveryTheme(
    'a step card',
    () => Column(
      spacing: 12,
      children: [
        for (final status in RefractionStepStatus.values)
          RefractionStepCard(
            icon: const Icon(Icons.mic_none),
            title: 'Microphone',
            reason: 'So that others can hear you.',
            status: status,
            liveHint: 'Waiting for the change.',
            expanded: status == RefractionStepStatus.needed,
            instructionsTitle: 'On your computer',
            instructions: const ['Open **Settings**.', 'Turn the app on.'],
            troubleshooting: const ['Restart the app.'],
            actionLabel: 'Open settings',
            onAction: () {},
          ),
      ],
    ),
    size: const Size(600, 1100),
  );

  testWidgets('the status goes below a title that needs the room', (
    tester,
  ) async {
    Future<(Rect, Rect)> show(String title, double width) async {
      await tester.pumpWidget(
        themed(
          RefractionStepCard(title: title, status: RefractionStepStatus.failed),
          width: width,
        ),
      );
      expect(tester.takeException(), isNull);
      return (
        tester.getRect(find.text(title)),
        tester.getRect(find.text('Failed')),
      );
    }

    final (short, beside) = await show('Camera', 340);
    expect(beside.center.dy, moreOrLessEquals(short.center.dy, epsilon: 1));
    // A long title wraps beside the status while it keeps room enough.
    final (long, still) = await show('Access for the whole computer', 340);
    expect(still.left, greaterThan(long.right));
    expect(still.top, lessThan(long.bottom));
    final (narrow, below) = await show('Access for the whole computer', 200);
    expect(below.top, greaterThan(narrow.bottom));
  });

  testWidgets('the line that opens the tips shows the focus', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionStepCard(
          title: 'Camera',
          troubleshooting: ['Restart.'],
        ),
        width: 400,
      ),
    );
    Iterable<BoxDecoration> rings() => tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where((box) => box.position == DecorationPosition.foreground)
        .map((box) => box.decoration as BoxDecoration)
        .where((decoration) => decoration.border != null);
    expect(rings(), isEmpty);
    await press(tester, LogicalKeyboardKey.tab);
    expect(rings(), hasLength(1));
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.text('Restart.'), findsOneWidget);
  });

  testWidgets('its title is a heading of the level asked for', (tester) async {
    for (final (card, level) in [
      (const RefractionStepCard(title: 'Camera'), 3),
      (const RefractionStepCard(title: 'Camera', headingLevel: 2), 2),
    ]) {
      await tester.pumpWidget(themed(card));
      expect(tester.getSemantics(find.text('Camera')).headingLevel, level);
    }
  });

  testWidgets('its style sets a closed card and the tips apart', (
    tester,
  ) async {
    Future<double> top({required bool expanded}) async {
      await tester.pumpWidget(
        themed(
          RefractionStepCard(
            title: 'Camera',
            expanded: expanded,
            troubleshooting: const ['Restart.'],
            style: const RefractionStepCardStyle(
              borderWidth: 0,
              padding: EdgeInsets.all(30),
              collapsedPadding: EdgeInsets.all(3),
              troubleshootingStyle: TextStyle(fontSize: 11),
              troubleshootingTitleStyle: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          width: 400,
        ),
      );
      return tester.getTopLeft(find.text('Camera')).dy -
          tester.getTopLeft(find.byType(RefractionStepCard)).dy;
    }

    expect(await top(expanded: false), 3);
    expect(await top(expanded: true), 30);
    final opener = tester.widget<Text>(find.text('Having trouble?')).style!;
    expect((opener.fontSize, opener.fontWeight), (11, FontWeight.w900));
    await tester.tap(find.text('Having trouble?'));
    await tester.pumpAndSettle();
    final tip = tester
        .widget<RefractionMarkupText>(find.byType(RefractionMarkupText))
        .style!;
    expect(tip.fontSize, 11);
    expect(tip.fontWeight, isNot(FontWeight.w900));
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionInstructionListStyle(background: brand),
        RefractionBadgeStyle(padding: EdgeInsets.all(9)),
        RefractionStepCardStyle(
          background: brand,
          padding: EdgeInsets.all(30),
          statuses: {
            RefractionStepStatus.granted: RefractionBadgeStyle(
              background: brand,
            ),
          },
        ),
      ],
    );
    Future<void> show(
      RefractionThemeData theme, [
      RefractionStepCardStyle? style,
    ]) async {
      await tester.pumpWidget(
        themed(
          RefractionStepCard(
            title: 'Camera',
            status: RefractionStepStatus.granted,
            instructions: const ['Look.'],
            style: style,
          ),
          theme: theme,
          width: 400,
        ),
      );
      await tester.pumpAndSettle();
    }

    Container outer(Type of) => tester.widget(
      find
          .descendant(of: find.byType(of), matching: find.byType(Container))
          .first,
    );
    Color? fill(Type of) => (outer(of).decoration! as BoxDecoration).color;
    RefractionBadgeStyle badge() =>
        tester.widget<RefractionBadge>(find.byType(RefractionBadge)).style!;

    await show(data);
    expect(fill(RefractionStepCard), brand);
    expect(outer(RefractionStepCard).padding, const EdgeInsets.all(30));
    // The list and the status follow the theme's lists and badges.
    expect(fill(RefractionInstructionList), brand);
    expect(badge().background, brand);
    expect(badge().padding, isNull);

    await show(
      data,
      const RefractionStepCardStyle(
        background: own,
        instructions: RefractionInstructionListStyle(background: own),
      ),
    );
    expect(fill(RefractionStepCard), own);
    expect(outer(RefractionStepCard).padding, const EdgeInsets.all(30));
    expect(fill(RefractionInstructionList), own);

    final plain = RefractionThemeData.light();
    await show(plain);
    expect(fill(RefractionStepCard), plain.colors.card);
    expect(fill(RefractionInstructionList), plain.colors.muted);
    expect(badge().background, plain.colors.success);
  });

  testWidgets('open tips are a named list, and open and close in time', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionStepCard(
          title: 'Mic',
          troubleshooting: ['Restart it.', 'Ask.'],
        ),
      ),
    );
    await tester.tap(find.text('Having trouble?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    final shown = find
        .ancestor(
          of: find.text('Ask.', findRichText: true),
          matching: find.byType(SizeTransition),
        )
        .first;
    final half = tester.getSize(shown).height;
    await tester.pumpAndSettle();
    expect(tester.getSize(shown).height, greaterThan(half));
    expect(find.bySemanticsLabel('Having trouble?'), findsWidgets);
    expect(
      tester.getSemantics(find.text('Ask.', findRichText: true)),
      isSemantics(role: SemanticsRole.listItem),
    );
    handle.dispose();
  });

  testWidgets('the tips open at once for a person who wants less motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _small(
        const RefractionStepCard(title: 'Mic', troubleshooting: ['Ask.']),
        still: true,
      ),
    );
    await tester.tap(find.text('Having trouble?'));
    await tester.pump();
    await tester.pump();
    final opened = tester.getSize(find.byType(RefractionStepCard)).height;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(RefractionStepCard)).height, opened);
  });

  testWidgets('its status is at the left from right to left', (tester) async {
    await tester.pumpWidget(
      _small(
        const RefractionStepCard(
          title: 'Mic',
          status: RefractionStepStatus.needed,
        ),
        direction: TextDirection.rtl,
      ),
    );
    expect(
      tester.getTopRight(find.byType(RefractionBadge)).dx,
      lessThanOrEqualTo(tester.getTopLeft(find.text('Mic')).dx),
    );
  });
}

Widget _small(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 320,
  double scale = 1,
  bool still = false,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.light(),
    child: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(scale),
        disableAnimations: still,
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);
