import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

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
    escapeBehavior: escape,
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
          avatarUrl: null,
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

  testWidgets('still takes the names from before', (tester) async {
    final old = RefractionIncomingCallCard(
      callerName: 'Ada',
      // ignore: deprecated_member_use_from_same_package
      imageUrl: 'https://example.com/ada.png',
      // ignore: deprecated_member_use_from_same_package
      escape: RefractionIncomingCallEscape.decline,
      onAccept: () {},
      onDecline: () {},
    );
    expect(old.avatarUrl, 'https://example.com/ada.png');
    expect(old.escapeBehavior, RefractionIncomingCallEscape.decline);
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

  testWidgets('writes an hour or more with the hours', (tester) async {
    await tester.pumpWidget(
      app(
        card(
          timeout: const Duration(hours: 2),
          remaining: const Duration(seconds: 3725),
          timesOut: true,
        ),
      ),
    );
    expect(find.text('Ends in 1:02:05'), findsOneWidget);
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

  testWidgets('the pulse grows from behind the avatar and fades', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionIncomingCallCard(
          callerName: 'Ada',
          autofocus: false,
          style: const RefractionIncomingCallCardStyle(
            pulseColor: Color(0xFF00FF00),
            pulseDuration: Duration(seconds: 4),
          ),
          onAccept: () {},
          onDecline: () {},
        ),
        still: false,
      ),
    );
    final disc = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).color == const Color(0xFF00FF00),
    );
    double opacity() => tester
        .widget<FadeTransition>(
          find.ancestor(of: disc, matching: find.byType(FadeTransition)).first,
        )
        .opacity
        .value;
    expect(tester.getSize(disc).width, closeTo(64 * 0.8, 0.01));
    expect(tester.getRect(disc).width, closeTo(64 * 0.8, 0.01));
    expect(opacity(), 1);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(tester.getRect(disc).width, greaterThan(64));
    expect(opacity(), lessThan(0.5));
    await tester.pump(const Duration(milliseconds: 1500));
    expect(tester.getRect(disc).width, closeTo(64 * 1.6, 0.01));
    expect(opacity(), 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('comes in from above, but not as a window of its own', (
    tester,
  ) async {
    double top() => tester.getTopLeft(find.text('Ada Lovelace')).dy;
    await tester.pumpWidget(app(card(), still: false));
    final start = top();
    await tester.pump(const Duration(milliseconds: 400));
    expect(top() - start, closeTo(8, 0.01));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      app(card(layout: RefractionIncomingCallLayout.window), still: false),
    );
    final window = top();
    await tester.pump(const Duration(milliseconds: 400));
    expect(top(), window);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the ring around the avatar goes thin when the time is up', (
    tester,
  ) async {
    const idle = Color(0xFF112233);
    BoxBorder? ring() =>
        (tester
                    .widget<Container>(
                      find
                          .ancestor(
                            of: find.byType(RefractionAvatar),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .border;
    Future<double> pump(Duration left) async {
      await tester.pumpWidget(
        app(
          RefractionIncomingCallCard(
            callerName: 'Ada',
            remaining: left,
            style: const RefractionIncomingCallCardStyle(haloIdleColor: idle),
            onTimeout: () {},
            onAccept: () {},
            onDecline: () {},
          ),
        ),
      );
      return tester.getTopLeft(find.text('Ada')).dy;
    }

    final ringing = await pump(const Duration(seconds: 5));
    expect(ring()!.top.width, 4);
    final still = await pump(Duration.zero);
    expect(ring()!.top, const BorderSide(color: idle, width: 2));
    expect(still, ringing);
    expect(tester.getSize(find.byType(RefractionAvatar)), const Size(64, 64));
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

  expectReadableInEveryTheme(
    'a ringing call and one whose time is up',
    () => Wrap(
      children: [
        for (final left in const [Duration(seconds: 25), Duration.zero])
          for (final kind in RefractionIncomingCallKind.values)
            RefractionIncomingCallCard(
              key: ValueKey((left, kind)),
              callerName: 'Ada Lovelace',
              kind: kind,
              detail: 'Design review',
              timeout: const Duration(seconds: 30),
              remaining: left,
              autofocus: false,
              onTimeout: () {},
              onAccept: () {},
              onDecline: () {},
            ),
      ],
    ),
    size: const Size(900, 900),
  );

  testWidgets('puts the buttons side by side, or below each other', (
    tester,
  ) async {
    Rect button(String label) => tester.getRect(
      find
          .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
          .first,
    );
    Future<void> pump(
      String decline,
      String accept, [
      TextDirection direction = TextDirection.ltr,
    ]) => tester.pumpWidget(
      app(
        // A dialog asks what is in it for its height.
        IntrinsicHeight(
          child: RefractionIncomingCallCard(
            callerName: 'Ada',
            declineLabel: decline,
            acceptLabel: accept,
            onAccept: () {},
            onDecline: () {},
          ),
        ),
        direction: direction,
      ),
    );

    for (final direction in TextDirection.values) {
      await pump('No', 'Yes', direction);
      final (no, yes) = (button('No'), button('Yes'));
      expect(no.top, yes.top);
      expect(no.width, yes.width);
      expect(no.left < yes.left, direction == TextDirection.ltr);
    }

    await pump('Send to voicemail', 'Yes');
    final (no, yes) = (button('Send to voicemail'), button('Yes'));
    expect(yes.top, no.bottom + 12);
    expect(yes.left, no.left);
    expect(yes.width, no.width);
    // The card's room at both sides, and its outline of one.
    expect(yes.width, 352 - 2 * 24 - 2 * 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    final themed = light.copyWith(
      componentStyles: [
        RefractionIncomingCallCardStyle(
          background: light.colors.secondary,
          acceptColor: light.colors.info,
          width: 300,
        ),
      ],
    );
    Future<void> pump(
      RefractionThemeData data, [
      RefractionIncomingCallCardStyle? style,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RefractionTheme(
            data: data,
            child: Scaffold(
              body: Center(
                child: RefractionIncomingCallCard(
                  callerName: 'Ada Lovelace',
                  autofocus: false,
                  onAccept: () {},
                  onDecline: () {},
                  style: style,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final cardFinder = find.byType(RefractionIncomingCallCard);
    BoxDecoration box(Finder finder) =>
        tester.widget<Container>(finder).decoration! as BoxDecoration;
    BoxDecoration surface() => box(
      find.descendant(of: cardFinder, matching: find.byType(Container)).first,
    );
    BoxDecoration accept() => box(
      find
          .ancestor(of: find.text('Accept'), matching: find.byType(Container))
          .first,
    );

    await pump(light);
    expect(surface().color, light.colors.card);
    expect(accept().color, light.colors.success);
    expect(tester.getSize(cardFinder).width, 352);

    await pump(themed);
    await tester.pumpAndSettle();
    expect(surface().color, light.colors.secondary);
    expect(accept().color, light.colors.info);
    expect(tester.getSize(cardFinder).width, 300);

    await pump(
      themed,
      RefractionIncomingCallCardStyle(
        background: light.colors.muted,
        acceptColor: light.colors.primary,
      ),
    );
    await tester.pumpAndSettle();
    expect(surface().color, light.colors.muted);
    expect(accept().color, light.colors.primary);
    expect(tester.getSize(cardFinder).width, 300);
  });

  testWidgets('is named after the caller, and its texts are read', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Scaffold(
            body: SingleChildScrollView(
              child: RefractionIncomingCallCard(
                callerName: 'Ada Lovelace',
                detail: 'Design review',
                layout: RefractionIncomingCallLayout.window,
                onAccept: () {},
                onDecline: () {},
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.text('Ada Lovelace')),
      isSemantics(isHeader: true, label: 'Ada Lovelace'),
    );
    expect(find.bySemanticsLabel('Design review'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the card itself is no stop for the Tab key', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Scaffold(
            body: RefractionIncomingCallCard(
              callerName: 'Ada',
              onAccept: () {},
              onDecline: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final card = FocusManager.instance.primaryFocus!;
    expect(card.debugLabel, 'incoming call');
    expect(card.skipTraversal, isTrue);
  });
}
