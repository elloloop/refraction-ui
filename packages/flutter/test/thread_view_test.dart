import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  group('RefractionThreadView', () {
    testWidgets('renders empty state without error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: const MaterialApp(
            home: Scaffold(body: RefractionThreadView(messages: [])),
          ),
        ),
      );

      // Verify no messages are rendered
      expect(find.byType(RefractionThreadView), findsOneWidget);
      expect(find.byType(Column), findsNothing);
    });

    testWidgets('renders single message correctly', (
      WidgetTester tester,
    ) async {
      final messages = [
        RefractionThreadMessageData(
          id: '1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Alice'),
          content: 'Hello, World!',
          timestamp: DateTime(2026, 1, 1, 10, 0),
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(body: RefractionThreadView(messages: messages)),
          ),
        ),
      );

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Hello, World!'), findsOneWidget);
      expect(find.text('10:00 AM'), findsOneWidget);
    });

    testWidgets('renders multiple messages', (WidgetTester tester) async {
      final messages = [
        RefractionThreadMessageData(
          id: '1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Alice'),
          content: 'Hello',
          timestamp: DateTime(2026, 1, 1, 10, 0),
        ),
        RefractionThreadMessageData(
          id: '2',
          author: const RefractionThreadMessageAuthor(id: 'u2', name: 'Bob'),
          content: 'Hi Alice',
          timestamp: DateTime(2026, 1, 1, 10, 5),
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(body: RefractionThreadView(messages: messages)),
          ),
        ),
      );

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Hi Alice'), findsOneWidget);
    });

    testWidgets('renders edited state', (WidgetTester tester) async {
      final messages = [
        RefractionThreadMessageData(
          id: '1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Alice'),
          content: 'Typo fix',
          timestamp: DateTime(2026, 1, 1, 10, 0),
          edited: true,
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(body: RefractionThreadView(messages: messages)),
          ),
        ),
      );

      expect(find.text('(edited)'), findsOneWidget);
    });

    testWidgets('calls onReply when reply button is tapped', (
      WidgetTester tester,
    ) async {
      String? repliedMessageId;

      final messages = [
        RefractionThreadMessageData(
          id: 'msg_1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Alice'),
          content: 'Click reply',
          timestamp: DateTime(2026, 1, 1, 10, 0),
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(
              body: RefractionThreadView(
                messages: messages,
                onReply: (id) => repliedMessageId = id,
              ),
            ),
          ),
        ),
      );

      // Need to hover to see the reply button since it has animated opacity,
      // but it's physically in the tree, we can just tap the text.
      final replyFinder = find.text('Reply');
      expect(replyFinder, findsOneWidget);

      await tester.tap(replyFinder);
      await tester.pumpAndSettle();

      expect(repliedMessageId, equals('msg_1'));
    });

    testWidgets('calls onReact when reaction is tapped', (
      WidgetTester tester,
    ) async {
      String? reactedMsgId;
      String? reactedEmoji;

      final messages = [
        RefractionThreadMessageData(
          id: 'msg_1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Alice'),
          content: 'Cool stuff',
          timestamp: DateTime(2026, 1, 1, 10, 0),
          reactions: [
            const RefractionThreadMessageReaction(
              emoji: '👍',
              count: 2,
              userReacted: false,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(
              body: RefractionThreadView(
                messages: messages,
                onReact: (msgId, emoji) {
                  reactedMsgId = msgId;
                  reactedEmoji = emoji;
                },
              ),
            ),
          ),
        ),
      );

      final reactionFinder = find.text('👍');
      expect(reactionFinder, findsOneWidget);

      await tester.tap(reactionFinder);
      await tester.pumpAndSettle();

      expect(reactedMsgId, equals('msg_1'));
      expect(reactedEmoji, equals('👍'));
    });

    testWidgets('expands and collapses replies', (WidgetTester tester) async {
      final messages = [
        RefractionThreadMessageData(
          id: '1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Alice'),
          content: 'Has replies',
          timestamp: DateTime(2026, 1, 1, 10, 0),
          replies: [
            RefractionThreadMessageData(
              id: '1.1',
              author: const RefractionThreadMessageAuthor(
                id: 'u2',
                name: 'Bob',
              ),
              content: 'I am a reply',
              timestamp: DateTime(2026, 1, 1, 10, 5),
            ),
          ],
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(body: RefractionThreadView(messages: messages)),
          ),
        ),
      );

      // The reply should not be visible initially
      expect(find.text('I am a reply'), findsNothing);

      // Find the reply indicator
      final indicatorFinder = find.text('1 reply');
      expect(indicatorFinder, findsOneWidget);

      // Tap to expand
      await tester.tap(indicatorFinder);
      await tester.pumpAndSettle();

      // Reply should now be visible
      expect(find.text('I am a reply'), findsOneWidget);

      // Tap again to collapse
      await tester.tap(indicatorFinder);
      await tester.pumpAndSettle();

      // Reply should be hidden
      expect(find.text('I am a reply'), findsNothing);
    });

    testWidgets('renders attachments correctly', (WidgetTester tester) async {
      final messages = [
        RefractionThreadMessageData(
          id: '1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Alice'),
          content: 'Check this out',
          timestamp: DateTime(2026, 1, 1, 10, 0),
          attachments: [
            const RefractionThreadMessageAttachment(
              id: 'a1',
              name: 'document.pdf',
              url: 'https://example.com/document.pdf',
              type: 'application/pdf',
            ),
          ],
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(body: RefractionThreadView(messages: messages)),
          ),
        ),
      );

      expect(find.text('document.pdf'), findsOneWidget);
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
    });

    testWidgets('supports deep nesting of replies', (
      WidgetTester tester,
    ) async {
      final messages = [
        RefractionThreadMessageData(
          id: '1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Alice'),
          content: 'Level 0',
          timestamp: DateTime(2026, 1, 1, 10, 0),
          replies: [
            RefractionThreadMessageData(
              id: '1.1',
              author: const RefractionThreadMessageAuthor(
                id: 'u2',
                name: 'Bob',
              ),
              content: 'Level 1',
              timestamp: DateTime(2026, 1, 1, 10, 5),
              replies: [
                RefractionThreadMessageData(
                  id: '1.1.1',
                  author: const RefractionThreadMessageAuthor(
                    id: 'u1',
                    name: 'Alice',
                  ),
                  content: 'Level 2',
                  timestamp: DateTime(2026, 1, 1, 10, 10),
                ),
              ],
            ),
          ],
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: RefractionThreadView(messages: messages),
              ),
            ),
          ),
        ),
      );

      // Expand level 0
      await tester.tap(find.text('1 reply'));
      await tester.pumpAndSettle();
      expect(find.text('Level 1'), findsOneWidget);

      // Expand level 1
      await tester.tap(find.text('1 reply').last);
      await tester.pumpAndSettle();
      expect(find.text('Level 2'), findsOneWidget);
    });

    testWidgets('avatar fallbacks render properly', (
      WidgetTester tester,
    ) async {
      final messages = [
        RefractionThreadMessageData(
          id: '1',
          author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Zack'),
          content: 'No avatar',
          timestamp: DateTime(2026, 1, 1, 10, 0),
        ),
      ];

      await tester.pumpWidget(
        RefractionTheme(
          data: RefractionThemeData.light(),
          child: MaterialApp(
            home: Scaffold(body: RefractionThreadView(messages: messages)),
          ),
        ),
      );

      // Should show 'Z' as fallback
      expect(find.text('Z'), findsOneWidget);
    });
  });

  final thread = [
    RefractionThreadMessageData(
      id: '1',
      author: const RefractionThreadMessageAuthor(id: 'u1', name: 'Ada'),
      content: 'The plans',
      timestamp: DateTime(2026, 1, 1, 10),
      edited: true,
      attachments: const [
        RefractionThreadMessageAttachment(
          id: 'f',
          name: 'plans.pdf',
          url: '',
          type: 'application/pdf',
          size: 2048,
        ),
      ],
      reactions: const [
        RefractionThreadMessageReaction(
          emoji: '👍',
          count: 2,
          userReacted: true,
        ),
        RefractionThreadMessageReaction(
          emoji: '🎉',
          count: 1,
          userReacted: false,
        ),
      ],
      replies: [
        RefractionThreadMessageData(
          id: '2',
          author: const RefractionThreadMessageAuthor(id: 'u2', name: 'Ben'),
          content: 'Thanks',
          timestamp: DateTime(2026, 1, 1, 10, 5),
        ),
      ],
    ),
  ];

  expectReadableInEveryTheme(
    'a thread',
    () => RefractionThreadView(messages: thread, onReply: (_) {}),
  );

  testWidgets('its own style wins over the one of the theme, field by field', (
    tester,
  ) async {
    const brand = Color(0xFF112233);
    const own = Color(0xFF445566);
    Future<void> show([RefractionThreadViewStyle? style]) => tester.pumpWidget(
      themed(
        RefractionThreadView(messages: thread, style: style),
        theme: RefractionThemeData.light().copyWith(
          componentStyles: const [
            RefractionThreadViewStyle(
              nameStyle: TextStyle(color: brand),
              textStyle: TextStyle(color: brand, fontSize: 17),
            ),
          ],
        ),
      ),
    );
    TextStyle style(String text) => tester.widget<Text>(find.text(text)).style!;

    await show();
    expect(style('Ada').color, brand);
    expect(style('The plans').color, brand);
    expect(style('The plans').fontSize, 17);

    await show(
      const RefractionThreadViewStyle(textStyle: TextStyle(color: own)),
    );
    expect(style('Ada').color, brand);
    expect(style('The plans').color, own);
    expect(style('The plans').fontSize, 17);
  });

  testWidgets('Reply shows under the mouse, by keyboard and without a mouse', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(RefractionThreadView(messages: thread, onReply: (_) {})),
    );
    double shown() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text('Reply'),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(shown(), 1, reason: 'nothing can hover');

    final mouse = await hover(tester, find.text('The plans'));
    expect(shown(), 1);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(shown(), 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(shown(), 1);
  });

  testWidgets('without callbacks nothing can be pressed but the replies', (
    tester,
  ) async {
    await tester.pumpWidget(themed(RefractionThreadView(messages: thread)));
    expect(find.text('Reply'), findsNothing);
    expect(
      tester.getSemantics(find.text('👍')),
      isSemantics(
        label: '👍 2 reactions, you reacted',
        isImage: true,
        isButton: false,
        hasTapAction: false,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Thanks'), findsOneWidget, reason: 'the first stop');
  });

  testWidgets('an attachment opens with a press', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionThreadView(
          messages: thread,
          onAttachmentTap: (attachment) => opened.add(attachment.id),
        ),
      ),
    );
    await tester.tap(find.text('plans.pdf'));
    expect(opened, ['f']);
  });

  testWidgets('a screen reader hears who wrote each message', (tester) async {
    await tester.pumpWidget(
      themed(RefractionThreadView(messages: thread, currentUserId: 'u1')),
    );
    expect(find.bySemanticsLabel('Message thread'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Message from Ada (you) at 10:00 AM'),
      findsOneWidget,
    );
    await tester.tap(find.text('1 reply'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Message from Ben at 10:05 AM'),
      findsOneWidget,
    );
  });

  testWidgets('the room between messages is one of its settings', (
    tester,
  ) async {
    Future<double> gap([double? own]) async {
      await tester.pumpWidget(
        themed(
          RefractionThreadView(
            messages: [
              for (final id in ['a', 'b'])
                RefractionThreadMessageData(
                  id: id,
                  author: const RefractionThreadMessageAuthor(
                    id: 'u1',
                    name: 'Ada',
                  ),
                  content: id,
                  timestamp: DateTime(2026),
                ),
            ],
            style: RefractionThreadViewStyle(messageGap: own),
          ),
        ),
      );
      final rows = find.byType(AnimatedContainer);
      return tester.getTopLeft(rows.at(1)).dy -
          tester.getBottomLeft(rows.at(0)).dy;
    }

    expect(await gap(), 4);
    expect(await gap(12), 12);
  });

  testWidgets('the replies are behind a button that says so', (tester) async {
    await tester.pumpWidget(themed(RefractionThreadView(messages: thread)));
    final toggle = find.text('1 reply');
    expect(
      tester.getSemantics(toggle),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
    );
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(toggle),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
    );
    // The face of an answer stands under the words it answers.
    expect(
      tester.getTopLeft(find.byType(RefractionAvatar).last).dx,
      tester.getTopLeft(find.text('The plans')).dx,
    );
  });
}
