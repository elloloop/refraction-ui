import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool still = true,
  double width = 500,
  double height = 600,
  double scale = 1,
}) => MaterialApp(
  home: RefractionTheme(
    data: RefractionThemeData.minimalLight(),
    child: MediaQuery(
      data: MediaQueryData(
        disableAnimations: still,
        textScaler: TextScaler.linear(scale),
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              height: height,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  late List<String> calls;
  setUp(() => calls = []);

  RefractionIncomingCallCard card({
    Duration? timeout,
    Duration? remaining,
    bool timesOut = false,
    RefractionIncomingCallEscape escape = RefractionIncomingCallEscape.none,
    RefractionIncomingCallKind kind = RefractionIncomingCallKind.audio,
    RefractionIncomingCallLayout layout = RefractionIncomingCallLayout.overlay,
  }) => RefractionIncomingCallCard(
    callerName: 'Ada Lovelace',
    kind: kind,
    layout: layout,
    timeout: timeout,
    remaining: remaining,
    escape: escape,
    onAccept: () => calls.add('accept'),
    onDecline: () => calls.add('decline'),
    onDismiss: () => calls.add('dismiss'),
    onTimeout: timesOut ? () => calls.add('timeout') : null,
  );

  Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await tester.pump();
  }

  testWidgets('answers and declines, and says who is calling', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(card()));

    expect(
      find.bySemanticsLabel('Ada Lovelace, Incoming audio call'),
      findsOneWidget,
    );
    expect(find.text('AL'), findsOneWidget);
    expect(find.textContaining('Ends in'), findsNothing);
    expect(
      tester.getSemantics(find.text('Accept')),
      isSemantics(isButton: true, label: 'Accept'),
    );

    await tester.tap(find.text('Accept'));
    await tester.tap(find.text('Decline'));
    expect(calls, ['accept', 'decline']);
    handle.dispose();
  });

  testWidgets('says where the call is from', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionIncomingCallCard(
          callerName: 'Ada Lovelace',
          kindLabel: 'Ringing',
          detail: 'Design review',
          imageUrl: null,
          onAccept: () {},
          onDecline: () {},
        ),
      ),
    );
    expect(find.text('Design review'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Ada Lovelace, Ringing, Design review'),
      findsOneWidget,
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    Color fill() =>
        (tester
                    .widget<Container>(
                      find
                          .ancestor(
                            of: find.text('Accept'),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color!;
    final resting = fill();
    await mouse.moveTo(tester.getCenter(find.text('Accept')));
    await tester.pumpAndSettle();
    expect(fill(), isNot(resting));
  });

  testWidgets('takes the focus itself, so Enter does not answer', (
    tester,
  ) async {
    await tester.pumpWidget(app(card()));
    await tester.pump();

    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.space);
    await key(tester, LogicalKeyboardKey.escape);
    expect(calls, isEmpty);

    // Decline comes first, then Accept.
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.enter);
    expect(calls, ['decline', 'accept']);
  });

  testWidgets('does with Escape what it is told', (tester) async {
    for (final (escape, result) in [
      (RefractionIncomingCallEscape.decline, 'decline'),
      (RefractionIncomingCallEscape.dismiss, 'dismiss'),
    ]) {
      await tester.pumpWidget(app(card(escape: escape)));
      await tester.pump();
      await key(tester, LogicalKeyboardKey.escape);
      expect(calls.removeLast(), result);
    }
  });

  testWidgets('takes the focus from a field, and gives it back', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    Widget screen({required bool ringing}) => app(
      Column(
        children: [
          TextField(focusNode: node),
          if (ringing) Expanded(child: card()),
        ],
      ),
    );
    await tester.pumpWidget(screen(ringing: false));
    node.requestFocus();
    await tester.pump();

    await tester.pumpWidget(screen(ringing: true));
    await tester.pump();
    expect(node.hasFocus, isFalse);

    await tester.pumpWidget(screen(ringing: false));
    await tester.pump();
    expect(node.hasPrimaryFocus, isTrue);
  });

  testWidgets('counts down by itself and reports the end once', (tester) async {
    await tester.pumpWidget(
      app(card(timeout: const Duration(seconds: 2), timesOut: true)),
    );
    expect(find.text('Ends in 0:02'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Ends in 0:01'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Ends in 0:00'), findsOneWidget);
    expect(calls, ['timeout']);
  });

  testWidgets('declines at the end without a handler of its own', (
    tester,
  ) async {
    await tester.pumpWidget(app(card(timeout: const Duration(seconds: 1))));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(calls, ['decline']);
  });

  testWidgets('shows the time the app keeps, and starts over with a new one', (
    tester,
  ) async {
    const total = Duration(seconds: 30);
    Widget at(Duration? left, {Duration timeout = total}) =>
        app(card(timeout: timeout, remaining: left, timesOut: true));

    await tester.pumpWidget(at(const Duration(milliseconds: 400)));
    expect(find.text('Ends in 0:01'), findsOneWidget);
    await tester.pumpWidget(at(const Duration(minutes: 2)));
    expect(find.text('Ends in 0:30'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Ends in 0:30'), findsOneWidget);

    await tester.pumpWidget(at(const Duration(seconds: -1)));
    await tester.pump();
    expect(calls, ['timeout']);

    await tester.pumpWidget(at(null, timeout: const Duration(seconds: 9)));
    expect(find.text('Ends in 0:09'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows time left with no total, without a bar', (tester) async {
    await tester.pumpWidget(app(card(remaining: const Duration(seconds: 75))));
    expect(find.text('Ends in 1:15'), findsOneWidget);
    expect(find.byType(AnimatedFractionallySizedBox), findsNothing);
  });

  testWidgets('pulses while it rings, unless motion is unwelcome', (
    tester,
  ) async {
    Finder pulse() => find.descendant(
      of: find.byType(RefractionIncomingCallCard),
      matching: find.byType(ScaleTransition),
    );

    await tester.pumpWidget(app(card(), still: false));
    expect(pulse(), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));

    await tester.pumpWidget(app(card(remaining: Duration.zero), still: false));
    expect(pulse(), findsNothing);
    await tester.pumpAndSettle();

    await tester.pumpWidget(app(card()));
    expect(pulse(), findsNothing);
  });

  testWidgets('fills a window and fits large text in a small one', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        card(
          layout: RefractionIncomingCallLayout.window,
          kind: RefractionIncomingCallKind.video,
          timeout: const Duration(seconds: 30),
        ),
        direction: TextDirection.rtl,
        width: 240,
        height: 300,
        scale: 3,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(RefractionIncomingCallCard)),
      const Size(240, 300),
    );
    // Decline stays at the start.
    expect(
      tester.getCenter(find.text('Decline')).dx,
      greaterThan(tester.getCenter(find.text('Accept')).dx),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
