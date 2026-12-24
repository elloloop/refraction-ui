import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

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
      final icons = <IconData?>{};
      for (final status in RefractionStepStatus.values) {
        await tester.pumpWidget(card(status));
        expect(find.text(status.defaultLabel), findsOneWidget);
        icons.add(tester.widget<Icon>(find.byType(Icon)).icon);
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
        isSemantics(label: 'Granted', isLiveRegion: true),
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
}
