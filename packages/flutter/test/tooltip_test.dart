import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  testWidgets('open is the app\'s: the pointer only asks', (tester) async {
    final asked = <bool>[];
    Widget tooltip(bool open) => themed(
      RefractionTooltip(
        message: const Text('Hint'),
        open: open,
        onOpenChanged: asked.add,
        child: const Text('?'),
      ),
    );
    await tester.pumpWidget(tooltip(false));
    await hover(tester, find.text('?'));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(asked, [true]);
    expect(find.text('Hint'), findsNothing);

    await tester.pumpWidget(tooltip(true));
    await tester.pumpAndSettle();
    expect(find.text('Hint'), findsOneWidget);
  });

  testWidgets('defaultOpen shows it from the start, until Escape', (
    tester,
  ) async {
    final asked = <bool>[];
    await tester.pumpWidget(
      themed(
        RefractionTooltip(
          message: const Text('Hint'),
          defaultOpen: true,
          onOpenChanged: asked.add,
          child: const Text('?'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hint'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Hint'), findsNothing);
    expect(asked, [false]);
  });

  testWidgets('the style sets how long a tooltip takes to appear', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionTooltip(
          message: Text('Hint'),
          defaultOpen: true,
          style: RefractionTooltipStyle(duration: Duration(seconds: 1)),
          child: Text('?'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('large text makes the words of a tooltip as large', (
    tester,
  ) async {
    Future<double> height(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themed(
            const RefractionTooltip(message: Text('Hint'), child: Text('?')),
          ),
        ),
      );
      if (scale == 1) await hover(tester, find.text('?'));
      await tester.pumpAndSettle();
      return tester.getRect(find.text('Hint')).height;
    }

    final normal = await height(1);
    expect(await height(2), moreOrLessEquals(normal * 2, epsilon: 2));
  });

  expectReadableInEveryTheme(
    'a tooltip',
    () => Padding(
      padding: const EdgeInsets.all(80),
      child: RefractionTooltip(
        message: const Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [Icon(Icons.info_outline, size: 14), Text('Copy the link')],
        ),
        defaultOpen: true,
        child: const Text('?'),
      ),
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const fromTheme = Color(0xFF445566);
    final plain = RefractionThemeData.minimalLight();
    final data = plain.copyWith(
      componentStyles: const [
        RefractionTooltipStyle(
          background: fromTheme,
          textStyle: TextStyle(fontSize: 17),
        ),
      ],
    );
    Future<(Color?, double?)> look(
      RefractionThemeData theme,
      RefractionTooltipStyle? style,
    ) async {
      await tester.pumpWidget(
        themed(
          RefractionTooltip(
            defaultOpen: true,
            message: const Text('Hint'),
            style: style,
            child: const Text('?'),
          ),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      final text = DefaultTextStyle.of(tester.element(find.text('Hint'))).style;
      final box = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.text('Hint'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return ((box.decoration as BoxDecoration).color, text.fontSize);
    }

    expect(await look(plain, null), (plain.colors.primary, 12));
    expect(await look(data, null), (fromTheme, 17));
    expect(await look(data, const RefractionTooltipStyle(background: own)), (
      own,
      17,
    ));
  });

  testWidgets('it shows on the side it is told to, 6 from its child', (
    tester,
  ) async {
    for (final placement in RefractionPlacement.values) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(
          RefractionTooltip(
            defaultOpen: true,
            placement: placement,
            message: const Text('Hint'),
            child: const SizedBox.square(dimension: 60, child: Text('?')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final child = tester.getRect(find.byType(RefractionTooltip));
      // The box is its text and the room around it.
      final text = tester.getRect(find.text('Hint'));
      final box = Rect.fromLTRB(
        text.left - 10,
        text.top - 6,
        text.right + 10,
        text.bottom + 6,
      );
      expect(
        switch (placement) {
          RefractionPlacement.top => child.top - box.bottom,
          RefractionPlacement.right => box.left - child.right,
          RefractionPlacement.bottom => box.top - child.bottom,
          RefractionPlacement.left => child.left - box.right,
        },
        closeTo(6, 0.5),
        reason: '$placement',
      );
    }
  });

  testWidgets('the keyboard shows it at once, and Escape hides it', (
    tester,
  ) async {
    var outer = 0;
    Widget page({bool closeOnEscape = true}) => themed(
      CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () => outer++,
        },
        child: RefractionTooltip(
          closeOnEscape: closeOnEscape,
          message: const Text('Hint'),
          child: RefractionButton(onPressed: () {}, child: const Text('Send')),
        ),
      ),
    );
    await tester.pumpWidget(page());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text('Hint'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Hint'), findsNothing);
    // A dialog around it closes at the same press.
    expect(outer, 1);
  });

  testWidgets('a press hides it, and the focus of a press does not show it', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      themed(
        RefractionTooltip(
          message: const Text('Hint'),
          child: Focus(
            focusNode: focus,
            child: GestureDetector(
              onTap: focus.requestFocus,
              child: const Text('Send'),
            ),
          ),
        ),
      ),
    );
    final mouse = await hover(tester, find.text('Send'));
    expect(find.text('Hint'), findsOneWidget);
    await mouse.down(tester.getCenter(find.text('Send')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);
    expect(find.text('Hint'), findsNothing);
  });

  testWidgets('Escape hides one that only the pointer holds open', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(const RefractionTooltip(message: Text('Hint'), child: Text('?'))),
    );
    await hover(tester, find.text('?'));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Hint'), findsNothing);
  });

  testWidgets('a screen reader hears the words once while it shows', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(const RefractionTooltip(message: Text('Hint'), child: Text('?'))),
    );
    await hover(tester, find.text('?'));
    expect(find.text('Hint'), findsOneWidget);
    expect(find.bySemanticsLabel('Hint'), findsNothing);
    handle.dispose();
  });

  testWidgets('it grows from its child as it appears', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionTooltip(message: Text('Hint'), child: Text('?'))),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('?')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    double scale() => tester
        .widget<Transform>(
          find
              .ancestor(of: find.text('Hint'), matching: find.byType(Transform))
              .first,
        )
        .transform
        .storage[0];
    expect(scale(), closeTo(0.95, 0.001));
    await tester.pumpAndSettle();
    expect(scale(), 1);
  });

  testWidgets('a screen reader hears it with what it explains', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(const RefractionTooltip(message: Text('Hint'), child: Text('?'))),
    );
    expect(
      tester.getSemantics(find.text('?')),
      isSemantics(label: '?', tooltip: 'Hint'),
    );
    handle.dispose();
  });

  testWidgets('long words go on in the next line', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionTooltip(message: Text('word ' * 60), child: const Text('?')),
      ),
    );
    await hover(tester, find.text('?'));
    expect(
      tester.getSize(find.textContaining('word')).width,
      lessThanOrEqualTo(320),
    );
  });

  testWidgets('follows theme motionDuration when style duration is unset', (
    tester,
  ) async {
    const custom = Duration(milliseconds: 400);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light().copyWith(motionDuration: custom),
          child: const Scaffold(
            body: Center(
              child: RefractionTooltip(message: Text('Tip'), child: Text('?')),
            ),
          ),
        ),
      ),
    );
    await hover(tester, find.text('?'));
    final anim = tester.widget<TweenAnimationBuilder<double>>(
      find.byWidgetPredicate(
        (w) => w is TweenAnimationBuilder<double> && w.duration == custom,
      ),
    );
    expect(anim.duration, custom);
  });
}
