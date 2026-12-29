import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

const _picture = SizedBox(key: ValueKey('picture'), width: 36, height: 36);

void main() {
  final done = <String>[];
  setUp(done.clear);

  RefractionMessageAction action(
    IconData icon,
    String label, {
    bool destructive = false,
  }) => RefractionMessageAction(
    icon: Icon(icon),
    label: label,
    destructive: destructive,
    onSelected: () => done.add(label),
  );

  /// Two more than the toolbar has room for.
  List<RefractionMessageAction> five() => [
    action(Icons.reply, 'Reply'),
    action(Icons.add_reaction_outlined, 'React'),
    action(Icons.copy, 'Copy'),
    action(Icons.push_pin_outlined, 'Pin'),
    action(Icons.delete_outline, 'Delete', destructive: true),
  ];

  /// A row with something in every place.
  Widget full({
    bool outgoing = false,
    bool continuation = false,
    bool highlighted = false,
    bool tombstone = false,
  }) => RefractionMessageRow(
    authorName: 'Ana Silva',
    avatar: const RefractionAvatar(fallbackText: 'Ana Silva', size: 36),
    timestamp: '10:42',
    outgoing: outgoing,
    continuation: continuation,
    highlighted: highlighted,
    tombstone: tombstone,
    labels: const [Text('Forwarded')],
    quote: const Text('Shall we meet tomorrow, or later in the week?'),
    body: Text('Tomorrow is good for me. ' * 6),
    editedLabel: '(edited)',
    status: const Text('Read'),
    footer: RefractionReactionBar(
      reactions: const [
        RefractionReaction(id: 'yes', icon: Text('Yes'), count: 2),
      ],
      onToggle: (_) {},
    ),
    actions: five(),
    onTap: () {},
  );

  Finder row() => find.byType(RefractionMessageRow);

  bool toolbarShown() {
    final fade = find.byWidgetPredicate(
      (widget) => widget is AnimatedOpacity && widget.alwaysIncludeSemantics,
    );
    return fade.evaluate().isNotEmpty &&
        (fade.evaluate().first.widget as AnimatedOpacity).opacity == 1;
  }

  BoxDecoration surface(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(
                find
                    .descendant(
                      of: row(),
                      matching: find.byType(AnimatedContainer),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  Color ink(WidgetTester tester, String text) => tester
      .widget<RichText>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      )
      .text
      .style!
      .color!;

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  group('its look', () {
    expectReadableInEveryTheme(
      'a message',
      () => Column(
        children: [
          full(),
          full(continuation: true),
          full(outgoing: true),
          full(highlighted: true),
          full(tombstone: true),
        ],
      ),
      size: const Size(900, 1000),
    );

    testWidgets('its words can be read on every fill, in every theme', (
      tester,
    ) async {
      for (final MapEntry(key: name, value: theme) in themeSweep.entries) {
        await tester.pumpWidget(
          themed(
            RefractionMessageRow(
              key: ValueKey(name),
              authorName: 'Ana',
              timestamp: '10:42',
              quote: const Text('Earlier'),
              body: const Text('Good morning'),
              editedLabel: '(edited)',
              status: const Text('Read'),
              actions: five().reversed.toList(),
            ),
            theme: theme,
          ),
        );
        final colors = theme.colors;
        final page = colors.background;
        final fills = [
          page,
          ColorMath.mix(page, colors.muted, 0.5),
          Color.alphaBlend(colors.primarySoft, page),
        ];
        for (final text in [
          'Ana',
          '10:42',
          'Earlier',
          'Good morning',
          '(edited)',
          'Read',
        ]) {
          for (final fill in fills) {
            expect(
              ColorMath.contrast(ink(tester, text), fill),
              greaterThanOrEqualTo(4.5),
              reason: '$name: $text on $fill',
            );
          }
        }
        final destructive = IconTheme.of(
          tester.element(find.byIcon(Icons.delete_outline)),
        ).color!;
        for (final fill in [colors.popover, colors.accent]) {
          expect(
            ColorMath.contrast(destructive, Color.alphaBlend(fill, page)),
            greaterThanOrEqualTo(3),
            reason: '$name: Delete on $fill',
          );
        }
      }
    });

    for (final width in [390.0, 1280.0]) {
      testWidgets('it fits a window of ${width.toInt()}', (tester) async {
        tester.view.physicalSize = Size(width, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final theme in [
          RefractionThemeData.minimalLight(),
          RefractionThemeData.minimalDark(),
        ]) {
          for (final direction in TextDirection.values) {
            for (final scale in [1.0, 2.0]) {
              await tester.pumpWidget(
                themed(
                  Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.linear(scale)),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            full(),
                            full(continuation: true),
                            full(outgoing: true),
                            full(outgoing: true, continuation: true),
                          ],
                        ),
                      ),
                    ),
                  ),
                  theme: theme,
                  direction: direction,
                ),
              );
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: '${theme.colors.background} $direction $scale',
              );
              expect(tester.getSize(row().first).width, width);
            }
          }
        }
      });
    }

    testWidgets('own messages stand at the end of the line', (tester) async {
      for (final direction in TextDirection.values) {
        for (final outgoing in [false, true]) {
          await tester.pumpWidget(
            themed(
              RefractionMessageRow(
                authorName: 'Ana',
                avatar: _picture,
                body: const Text('Hi'),
                outgoing: outgoing,
              ),
              direction: direction,
              width: 390,
            ),
          );
          final box = tester.getRect(row());
          final picture = tester.getRect(find.byKey(_picture.key!));
          final words = tester.getRect(find.text('Hi'));
          final name = tester.getRect(find.text('Ana'));
          final left = (direction == TextDirection.ltr) != outgoing;
          final reason = '$direction, outgoing: $outgoing';
          if (left) {
            expect(picture.left - box.left, 16, reason: reason);
            expect(words.left - picture.right, 12, reason: reason);
            expect(name.left, words.left, reason: reason);
          } else {
            expect(box.right - picture.right, 16, reason: reason);
            expect(picture.left - words.right, 12, reason: reason);
            expect(name.right, words.right, reason: reason);
          }
        }
      }
    });

    testWidgets('its own style wins over the one of the theme', (tester) async {
      const brand = Color(0xFF112233);
      const own = Color(0xFF445566);
      Future<void> show({
        RefractionMessageRowStyle? style,
        bool outgoing = false,
      }) async {
        await tester.pumpWidget(
          themed(
            RefractionMessageRow(
              authorName: 'Ana',
              timestamp: '10:42',
              body: const Text('Hi'),
              outgoing: outgoing,
              style: style,
            ),
            theme: RefractionThemeData.minimalLight().copyWith(
              componentStyles: const [
                RefractionMessageRowStyle(
                  background: brand,
                  metaStyle: TextStyle(color: brand, fontSize: 17),
                  outgoing: RefractionMessageRowStyle(background: own),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      TextStyle clock() => tester.widget<Text>(find.text('10:42')).style!;

      await show();
      expect(surface(tester).color, brand);
      expect(clock().color, brand);
      expect(clock().fontSize, 17);

      await show(outgoing: true);
      expect(surface(tester).color, own);
      expect(clock().color, brand);

      await show(
        style: const RefractionMessageRowStyle(
          metaStyle: TextStyle(color: own),
        ),
      );
      expect(surface(tester).color, brand);
      expect(clock().color, own);
      expect(clock().fontSize, 17);
    });

    testWidgets('its picture, toolbar and menu take their own look', (
      tester,
    ) async {
      const brand = Color(0xFF112233);
      const danger = Color(0xFF445566);
      const corners = BorderRadius.all(Radius.circular(4));
      await tester.pumpWidget(
        themed(
          RefractionMessageRow(
            authorName: 'Ana',
            avatar: _picture,
            body: const Text('Hi'),
            highlighted: true,
            maxInlineActions: 3,
            moreActionsIcon: const Icon(Icons.more_vert),
            actions: [
              action(Icons.reply, 'Reply'),
              action(Icons.block, 'Report', destructive: true),
              action(Icons.copy, 'Copy'),
              action(Icons.delete_outline, 'Delete', destructive: true),
            ],
            style: const RefractionMessageRowStyle(
              avatarBorderRadius: corners,
              toolbarForeground: brand,
              toolbarBorderWidth: 3,
              destructiveForeground: danger,
              highlightBorderWidth: 5,
              duration: Duration(milliseconds: 40),
            ),
          ),
        ),
      );
      expect(
        tester
            .widget<ClipRRect>(
              find.ancestor(
                of: find.byKey(_picture.key!),
                matching: find.byType(ClipRRect),
              ),
            )
            .borderRadius,
        corners,
      );

      Color icon(IconData of) =>
          IconTheme.of(tester.element(find.byIcon(of))).color!;
      expect(icon(Icons.reply), brand);
      expect(icon(Icons.more_vert), brand);
      expect(icon(Icons.block), danger);

      final borders = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: row(), matching: find.byType(DecoratedBox)),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((box) => box.border)
          .whereType<Border>();
      expect(borders.map((border) => border.top.width), contains(3));
      final animated = find.descendant(
        of: row(),
        matching: find.byType(AnimatedContainer),
      );
      expect(
        tester.widgetList<AnimatedContainer>(animated).map((w) => w.duration),
        contains(const Duration(milliseconds: 40)),
      );

      await tester.longPress(find.text('Hi'));
      await tester.pumpAndSettle();
      expect(ink(tester, 'Delete'), danger);
    });
  });

  testWidgets('a message that goes on from the one before has no name', (
    tester,
  ) async {
    Widget message({required bool continuation}) => RefractionMessageRow(
      authorName: 'Ana',
      avatar: _picture,
      timestamp: '10:42',
      body: Text(continuation ? 'And another' : 'One'),
      continuation: continuation,
    );
    await tester.pumpWidget(
      themed(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [message(continuation: false), message(continuation: true)],
        ),
        width: 390,
      ),
    );
    expect(find.text('Ana'), findsOneWidget);
    expect(find.byKey(_picture.key!), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('And another')).dx,
      tester.getTopLeft(find.text('One')).dx,
    );
    // It is still there for a screen reader.
    expect(find.semantics.byLabel('Ana, 10:42\nAnd another'), findsOne);

    double time() => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: row().last,
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(time(), 0);
    await hover(tester, find.text('And another'));
    expect(time(), 1);
  });

  testWidgets('a screen reader reads a message as one', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionMessageRow(
          authorName: 'Ana',
          avatar: const RefractionAvatar(fallbackText: 'Ana', size: 36),
          timestamp: '10:42',
          body: const Text('Good morning'),
          editedLabel: '(edited)',
          actions: five(),
        ),
      ),
    );
    expect(
      tester.getSemantics(row()),
      isSemantics(
        label: 'Ana, 10:42\nGood morning\n(edited)',
        hasLongPressAction: true,
        hasTapAction: false,
      ),
    );
    tester.semantics.longPress(
      find.semantics.byLabel('Ana, 10:42\nGood morning\n(edited)'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);

    await tester.pumpWidget(
      themed(
        const RefractionMessageRow(
          authorName: 'Ana',
          timestamp: '10:42',
          semanticLabel: 'You, this morning',
          body: Text('Good morning'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('You, this morning\nGood morning'), findsOne);
  });

  group('the actions', () {
    Widget message({
      Widget body = const Text('Good morning'),
      bool tombstone = false,
      VoidCallback? onTap,
      VoidCallback? onLongPress,
      Duration longPressDelay = kLongPressTimeout,
      TextDirection direction = TextDirection.ltr,
    }) => themed(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RefractionMessageRow(
            authorName: 'Ana',
            timestamp: '10:42',
            body: body,
            tombstone: tombstone,
            actions: five(),
            onTap: onTap,
            onLongPress: onLongPress,
            longPressDelay: longPressDelay,
          ),
          RefractionButton(onPressed: () {}, child: const Text('After')),
        ],
      ),
      direction: direction,
      width: 600,
    );

    Future<void> click(
      WidgetTester tester,
      TestGesture mouse,
      Finder finder,
    ) async {
      final at = tester.getCenter(finder);
      await mouse.moveTo(at);
      await tester.pump();
      await mouse.down(at);
      await mouse.up();
      await tester.pumpAndSettle();
    }

    testWidgets('a mouse brings the toolbar, with the rest behind a button', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(message(onTap: () => taps++));
      expect(toolbarShown(), isFalse);

      // What cannot be seen cannot be pressed.
      await tester.tap(find.byIcon(Icons.reply), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(done, isEmpty);
      expect(taps, 1);

      final mouse = await hover(tester, find.text('Good morning'));
      await tester.pumpAndSettle();
      expect(toolbarShown(), isTrue);
      expect(find.byIcon(Icons.copy), findsOneWidget);
      expect(find.byIcon(Icons.push_pin_outlined), findsNothing);

      await click(tester, mouse, find.byIcon(Icons.reply));
      expect(done, ['Reply']);
      expect(taps, 1, reason: 'the row is not pressed');

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(toolbarShown(), isFalse);
    });

    testWidgets('the toolbar waits for its menu, and then goes', (
      tester,
    ) async {
      await tester.pumpWidget(message());
      final mouse = await hover(tester, find.text('Good morning'));
      await click(tester, mouse, findLineIcon(RefractionIcons.more));
      expect(find.text('Pin'), findsOneWidget);
      expect(find.text('Copy'), findsNothing);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(toolbarShown(), isTrue);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.text('Pin'), findsNothing);
      expect(toolbarShown(), isFalse);
    });

    testWidgets('a finger that is held opens all of them, a mouse does not', (
      tester,
    ) async {
      await tester.pumpWidget(message());
      final at = tester.getCenter(find.text('Good morning'));
      final mouse = await tester.startGesture(
        at,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(seconds: 1));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsNothing);
      await mouse.removePointer();

      await tester.longPress(find.text('Good morning'));
      await tester.pumpAndSettle();
      for (final label in ['Reply', 'React', 'Copy', 'Pin', 'Delete']) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(done, ['Delete']);
      expect(find.text('Pin'), findsNothing);
    });

    testWidgets('a secondary click opens all of them', (tester) async {
      await tester.pumpWidget(message());
      await tester.tapAt(
        tester.getCenter(find.text('Good morning')),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      expect(find.text('Reply'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('onLongPress takes the place of the menu, for touch alone', (
      tester,
    ) async {
      var held = 0;
      await tester.pumpWidget(message(onLongPress: () => held++));
      final at = tester.getCenter(find.text('Good morning'));
      final mouse = await tester.startGesture(
        at,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(seconds: 1));
      await mouse.up();
      expect(held, 0);

      await tester.longPress(find.text('Good morning'));
      await tester.pumpAndSettle();
      expect(held, 1);
      expect(find.text('Pin'), findsNothing);
    });

    testWidgets('longPressDelay is how long a finger rests', (tester) async {
      Future<void> hold(int milliseconds) async {
        final finger = await tester.startGesture(
          tester.getCenter(find.text('Good morning')),
        );
        await tester.pump(Duration(milliseconds: milliseconds));
        await finger.up();
        await tester.pumpAndSettle();
      }

      const delay = Duration(milliseconds: 900);
      var held = 0;
      await tester.pumpWidget(
        message(onLongPress: () => held++, longPressDelay: delay),
      );
      await hold(800);
      expect(held, 0);
      await hold(950);
      expect(held, 1);

      await tester.pumpWidget(message(longPressDelay: delay));
      await hold(800);
      expect(find.text('Pin'), findsNothing);
      await hold(950);
      expect(find.text('Pin'), findsOneWidget);
    });

    testWidgets('the arrow keys reach what leads the toolbar', (tester) async {
      final first = FocusNode();
      addTearDown(first.dispose);
      await tester.pumpWidget(
        themed(
          RefractionMessageRow(
            authorName: 'Ada',
            toolbarLeading: TextButton(
              focusNode: first,
              onPressed: () {},
              child: const Text('+1'),
            ),
            actions: [
              RefractionMessageAction(
                label: 'Reply',
                icon: const Icon(Icons.reply),
                onSelected: () {},
              ),
            ],
            body: const Text('Good morning'),
          ),
        ),
      );
      await tester.pump();
      // The first Tab is the row's, the next the toolbar's first thing.
      await press(tester, LogicalKeyboardKey.tab);
      for (var i = 0; i < 2 && !first.hasFocus; i++) {
        await press(tester, LogicalKeyboardKey.tab);
      }
      expect(first.hasFocus, isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(first.hasFocus, isFalse);
      expect(
        Focus.of(tester.element(find.byIcon(Icons.reply))).hasFocus,
        isTrue,
      );
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(first.hasFocus, isTrue);
    });

    testWidgets('the keyboard has them in one stop', (tester) async {
      bool on(Object icon) => Focus.of(tester.element(findIcon(icon))).hasFocus;

      await tester.pumpWidget(message());
      await press(tester, LogicalKeyboardKey.tab);
      expect(toolbarShown(), isTrue);
      expect(on(Icons.reply), isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(on(Icons.add_reaction_outlined), isTrue);
      await press(tester, LogicalKeyboardKey.enter);
      expect(done, ['React']);

      await press(tester, LogicalKeyboardKey.end);
      expect(on(RefractionIcons.more), isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(on(Icons.reply), isTrue, reason: 'the arrow keys go round');
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(on(RefractionIcons.more), isTrue);
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text('Pin'), findsOneWidget);
      // On the first row: the next one is Delete.
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      expect(done, ['React', 'Delete']);
      expect(on(RefractionIcons.more), isTrue);

      await press(tester, LogicalKeyboardKey.enter);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.text('Pin'), findsNothing);
      expect(on(RefractionIcons.more), isTrue);
      expect(toolbarShown(), isTrue);

      await press(tester, LogicalKeyboardKey.tab);
      expect(toolbarShown(), isFalse, reason: 'the focus is on After');
    });

    testWidgets('the arrow keys follow the direction of the text', (
      tester,
    ) async {
      await tester.pumpWidget(message(direction: TextDirection.rtl));
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      await press(tester, LogicalKeyboardKey.enter);
      expect(done, ['React']);
    });

    testWidgets('the toolbar is out of the way of selected text', (
      tester,
    ) async {
      await tester.pumpWidget(
        message(body: const SelectableText('Good morning')),
      );
      final mouse = await hover(tester, find.byType(SelectableText));
      expect(toolbarShown(), isTrue);
      await mouse.down(tester.getCenter(find.byType(SelectableText)));
      await mouse.moveBy(const Offset(30, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(toolbarShown(), isFalse);

      await mouse.up();
      await tester.pump();
      await mouse.moveBy(const Offset(1, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(toolbarShown(), isTrue);

      // The text has the focus now, which does not hold the toolbar.
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(toolbarShown(), isFalse);
    });

    testWidgets('a deleted message has none, also while its menu is open', (
      tester,
    ) async {
      await tester.pumpWidget(message());
      await tester.longPress(find.text('Good morning'));
      await tester.pumpAndSettle();
      expect(find.text('Reply'), findsOneWidget);

      await tester.pumpWidget(message(tombstone: true));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Reply'), findsNothing);
      expect(find.text('Good morning'), findsNothing);
      expect(find.byIcon(Icons.reply), findsNothing);
      expect(
        find.semantics.byLabel('Ana, 10:42\nThis message was deleted'),
        findsOne,
      );

      await tester.longPress(find.text('This message was deleted'));
      await tester.pumpAndSettle();
      expect(find.text('Reply'), findsNothing);
    });
  });

  group('as on a web page', () {
    Widget message({int maxInline = 3, double avatarSize = 36}) => themed(
      RefractionMessageRow(
        authorName: 'Ana',
        avatar: _picture,
        body: const Text('Good morning'),
        footer: const Text('3 replies'),
        actions: five(),
        maxInlineActions: maxInline,
        avatarSize: avatarSize,
      ),
    );

    TextStyle styleOf(WidgetTester tester, String text) => tester
        .widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .text
        .style!;

    testWidgets('what stands below the words has their text', (tester) async {
      await tester.pumpWidget(message());
      final body = styleOf(tester, 'Good morning');
      expect(body.fontSize! * body.height!, 20);
      expect(styleOf(tester, '3 replies').fontSize, body.fontSize);
    });

    testWidgets('its words can be selected with a mouse', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await tester.pumpWidget(message());
      expect(
        find.ancestor(
          of: find.text('Good morning'),
          matching: find.byType(SelectionArea),
        ),
        findsOneWidget,
      );
      await tester.tapAt(
        tester.getCenter(find.text('Good morning')),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      // The row's menu, not the one for selected words.
      expect(find.text('Delete'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('a screen reader has the toolbar before anybody sees it', (
      tester,
    ) async {
      await tester.pumpWidget(message());
      expect(toolbarShown(), isFalse);
      expect(find.semantics.byLabel('Message actions'), findsOne);
      tester.semantics.tap(find.semantics.byLabel('Reply'));
      expect(done, ['Reply']);
    });

    testWidgets(
      'the menu is under the end of its button, which says it is open',
      (tester) async {
        await tester.pumpWidget(message());
        final mouse = await hover(tester, find.text('Good morning'));
        await tester.pumpAndSettle();
        final more = findLineIcon(RefractionIcons.more);
        await mouse.moveTo(tester.getCenter(more));
        await mouse.down(tester.getCenter(more));
        await mouse.up();
        await tester.pumpAndSettle();
        // No tooltip over the menu.
        expect(find.text('More actions'), findsNothing);
        final button = tester.getRect(
          find.ancestor(of: more, matching: find.byType(RefractionIconButton)),
        );
        final item = tester.getRect(
          find.ancestor(
            of: find.text('Pin'),
            matching: find.byType(MenuItemButton),
          ),
        );
        expect(item.width, lessThanOrEqualTo(160));
        expect(item.right, closeTo(button.right, 6));
        expect(
          tester.getSemantics(find.bySemanticsLabel('More actions')),
          isSemantics(isExpanded: true),
        );
      },
    );

    testWidgets('less than nothing is the usual number and size', (
      tester,
    ) async {
      await tester.pumpWidget(message(maxInline: -1, avatarSize: -1));
      expect(tester.takeException(), isNull);
      await hover(tester, find.text('Good morning'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.copy), findsOneWidget);
      expect(find.byIcon(Icons.push_pin_outlined), findsNothing);
      expect(
        tester.getTopLeft(find.text('Good morning')).dx -
            tester.getTopLeft(find.byKey(_picture.key!)).dx,
        36 + 12,
      );
    });
  });

  testWidgets('a row with onTap is pressed by a tap and by Enter', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      themed(
        RefractionMessageRow(
          authorName: 'Ana',
          body: const Text('Good morning'),
          onTap: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Good morning'));
    expect(taps, 1);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);
    expect(taps, 2);
    await press(tester, LogicalKeyboardKey.space);
    expect(taps, 3);
  });

  testWidgets('a message that is pointed out fades, or stays without motion', (
    tester,
  ) async {
    Widget app({required bool still, bool highlighted = true}) => themed(
      Builder(
        key: ValueKey(still),
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: RefractionMessageRow(
            authorName: 'Ana',
            body: const Text('Good morning'),
            highlighted: highlighted,
          ),
        ),
      ),
    );
    final fill = find.descendant(
      of: row(),
      matching: find.byType(AnimatedOpacity),
    );
    double opacity() => tester.widget<AnimatedOpacity>(fill).opacity;

    await tester.pumpWidget(app(still: false));
    await tester.pump(const Duration(milliseconds: 900));
    expect(opacity(), 1);
    await tester.pump(const Duration(milliseconds: 200));
    expect(opacity(), 0);
    await tester.pumpAndSettle();

    await tester.pumpWidget(app(still: true));
    await tester.pump(const Duration(seconds: 3));
    expect(opacity(), 1);
    await tester.pumpWidget(app(still: true, highlighted: false));
    expect(fill, findsNothing);
  });
}
