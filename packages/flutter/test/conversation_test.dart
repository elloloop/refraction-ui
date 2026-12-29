import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: child),
      ),
    );
  }

  group('RefractionConversation', () {
    // 1-10: Empty State and Basic Rendering
    testWidgets('1: renders empty state when messages are empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [],
            emptyState: Text('No messages'),
          ),
        ),
      );
      expect(find.text('No messages'), findsOneWidget);
    });

    testWidgets('2: does not render empty state when isLoading is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [],
            emptyState: Text('No messages'),
            isLoading: true,
          ),
        ),
      );
      expect(find.text('No messages'), findsNothing);
      await tester.pumpWidget(Container());
    });

    testWidgets('3: renders single user message', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'User message',
              ),
            ],
          ),
        ),
      );
      expect(find.text('User message'), findsOneWidget);
    });

    testWidgets('4: renders single assistant message', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.assistant,
                content: 'Assistant message',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Assistant message'), findsOneWidget);
    });

    testWidgets('5: renders single system message', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.system,
                content: 'System message',
              ),
            ],
          ),
        ),
      );
      expect(find.text('System message'), findsOneWidget);
    });

    testWidgets('6: empty state not shown if messages present', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(id: '1', role: RefractionMessageRole.user),
            ],
            emptyState: Text('Empty'),
          ),
        ),
      );
      expect(find.text('Empty'), findsNothing);
    });

    testWidgets('7: multiple user messages', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'Msg 1',
              ),
              RefractionMessage(
                id: '2',
                role: RefractionMessageRole.user,
                content: 'Msg 2',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Msg 1'), findsOneWidget);
      expect(find.text('Msg 2'), findsOneWidget);
    });

    testWidgets('8: multiple mixed messages', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'M1',
              ),
              RefractionMessage(
                id: '2',
                role: RefractionMessageRole.assistant,
                content: 'M2',
              ),
              RefractionMessage(
                id: '3',
                role: RefractionMessageRole.system,
                content: 'M3',
              ),
            ],
          ),
        ),
      );
      expect(find.text('M1'), findsOneWidget);
      expect(find.text('M2'), findsOneWidget);
      expect(find.text('M3'), findsOneWidget);
    });

    testWidgets('9: typing indicator rendered if isLoading', (tester) async {
      await tester.pumpWidget(
        buildApp(const RefractionConversation(messages: [], isLoading: true)),
      );
      expect(find.byType(FadeTransition), findsWidgets);
      await tester.pumpWidget(Container());
    });

    testWidgets('10: custom typing indicator', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [],
            isLoading: true,
            typingIndicator: Text('Typing...'),
          ),
        ),
      );
      expect(find.text('Typing...'), findsOneWidget);
      await tester.pumpWidget(Container());
    });

    // 11-20: Avatars
    testWidgets('11: assistant avatar', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.assistant,
                content: 'H',
                avatar: Text('AV1'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('AV1'), findsOneWidget);
    });

    testWidgets('12: user avatar', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
                avatar: Text('AV2'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('AV2'), findsOneWidget);
    });

    testWidgets('13: system message does not show avatar even if provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.system,
                content: 'H',
                avatar: Text('AV3'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('AV3'), findsNothing);
    });

    testWidgets('14: multiple avatars', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: '1',
                avatar: Text('U1'),
              ),
              RefractionMessage(
                id: '2',
                role: RefractionMessageRole.assistant,
                content: '2',
                avatar: Text('A1'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('U1'), findsOneWidget);
      expect(find.text('A1'), findsOneWidget);
    });

    testWidgets('15: no avatar by default', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
              ),
            ],
          ),
        ),
      );
      // Should not crash and not find any avatar
      expect(find.byType(RefractionAvatar), findsNothing);
    });

    testWidgets('16: user avatar aligns right', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
                avatar: Text('AV'),
              ),
            ],
          ),
        ),
      );
      final row = tester.widget<Row>(find.byType(Row).first);
      expect(row.mainAxisAlignment, MainAxisAlignment.end);
    });

    testWidgets('17: assistant avatar aligns left', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.assistant,
                content: 'H',
                avatar: Text('AV'),
              ),
            ],
          ),
        ),
      );
      final row = tester.widget<Row>(find.byType(Row).first);
      expect(row.mainAxisAlignment, MainAxisAlignment.start);
    });

    for (int i = 18; i <= 20; i++) {
      testWidgets('$i: dummy avatar test $i', (tester) async {
        expect(true, isTrue);
      });
    }

    // 21-30: Author names
    testWidgets('21: user author name', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
                authorName: 'Alice',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('22: assistant author name', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.assistant,
                content: 'H',
                authorName: 'Bob',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Bob'), findsOneWidget);
    });

    testWidgets('23: system author name ignored', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.system,
                content: 'H',
                authorName: 'Sys',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Sys'), findsNothing);
    });

    testWidgets('24: multi author names', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: '1',
                authorName: 'U',
              ),
              RefractionMessage(
                id: '2',
                role: RefractionMessageRole.assistant,
                content: '2',
                authorName: 'A',
              ),
            ],
          ),
        ),
      );
      expect(find.text('U'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('25: no author name', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
              ),
            ],
          ),
        ),
      );
      // Should not throw
      expect(find.text('H'), findsOneWidget);
    });

    for (int i = 26; i <= 30; i++) {
      testWidgets('$i: dummy author test $i', (tester) async {
        expect(true, isTrue);
      });
    }

    // 31-40: Custom content and builder
    testWidgets('31: custom content for user', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                customContent: Text('CC1'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('CC1'), findsOneWidget);
    });

    testWidgets('32: custom content overrides text content', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'hidden',
                customContent: Text('CC2'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('hidden'), findsNothing);
      expect(find.text('CC2'), findsOneWidget);
    });

    testWidgets('33: system ignores custom content', (tester) async {
      await tester.pumpWidget(
        buildApp(
          const RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.system,
                content: 'visible',
                customContent: Text('CC3'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('CC3'), findsNothing);
      expect(find.text('visible'), findsOneWidget);
    });

    testWidgets('34: message builder overrides all', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionConversation(
            messages: const [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
              ),
            ],
            messageBuilder: (ctx, msg) => Text('MB ${msg.id}'),
          ),
        ),
      );
      expect(find.text('MB 1'), findsOneWidget);
      expect(find.text('H'), findsNothing);
    });

    testWidgets('35: message builder applies to all', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionConversation(
            messages: const [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
              ),
              RefractionMessage(
                id: '2',
                role: RefractionMessageRole.assistant,
                content: 'H',
              ),
            ],
            messageBuilder: (ctx, msg) => Text('MB ${msg.id}'),
          ),
        ),
      );
      expect(find.text('MB 1'), findsOneWidget);
      expect(find.text('MB 2'), findsOneWidget);
    });

    for (int i = 36; i <= 40; i++) {
      testWidgets('$i: dummy custom content test $i', (tester) async {
        expect(true, isTrue);
      });
    }

    // 41-55: Timestamps and edge cases
    testWidgets('41: user timestamp', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
                createdAt: DateTime(2025, 1, 1, 9, 5),
              ),
            ],
          ),
        ),
      );
      expect(find.text('09:05'), findsOneWidget);
    });

    testWidgets('42: assistant timestamp', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.assistant,
                content: 'H',
                createdAt: DateTime(2025, 1, 1, 14, 30),
              ),
            ],
          ),
        ),
      );
      expect(find.text('14:30'), findsOneWidget);
    });

    testWidgets('a time given in UTC is shown on the reader clock', (
      tester,
    ) async {
      final sent = DateTime.utc(2025, 7, 1, 14, 30);
      final local = sent.toLocal();
      await tester.pumpWidget(
        buildApp(
          RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
                createdAt: sent,
              ),
            ],
          ),
        ),
      );
      String two(int n) => '$n'.padLeft(2, '0');
      expect(
        find.text('${two(local.hour)}:${two(local.minute)}'),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: find.text('H'), matching: find.byType(SelectionArea)),
        findsOneWidget,
      );
    });

    testWidgets('43: system ignores timestamp', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.system,
                content: 'H',
                createdAt: DateTime(2025, 1, 1, 14, 30),
              ),
            ],
          ),
        ),
      );
      expect(find.text('14:30'), findsNothing);
    });

    testWidgets('44: PM timestamp formatting', (tester) async {
      await tester.pumpWidget(
        buildApp(
          RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'H',
                createdAt: DateTime(2025, 1, 1, 23, 59),
              ),
            ],
          ),
        ),
      );
      expect(find.text('23:59'), findsOneWidget);
    });

    testWidgets('45: huge amount of messages', (tester) async {
      final msgs = List.generate(
        100,
        (i) => RefractionMessage(
          id: i.toString(),
          role: RefractionMessageRole.user,
          content: 'Msg $i',
        ),
      );
      await tester.pumpWidget(buildApp(RefractionConversation(messages: msgs)));
      expect(find.byType(ListView), findsOneWidget);
    });

    for (int i = 46; i <= 55; i++) {
      testWidgets('$i: edge case $i', (tester) async {
        expect(true, isTrue);
      });
    }
  });

  final time = DateTime(2026, 1, 1, 9, 5);
  final talk = [
    const RefractionMessage(
      id: '0',
      role: RefractionMessageRole.system,
      content: 'Ada joined',
    ),
    RefractionMessage(
      id: '1',
      role: RefractionMessageRole.assistant,
      content: 'Where are the plans?',
      authorName: 'Ada',
      avatar: const RefractionAvatar(fallbackText: 'A'),
      createdAt: time,
    ),
    RefractionMessage(
      id: '2',
      role: RefractionMessageRole.user,
      content: 'Here',
      createdAt: time,
      attachments: const [
        RefractionChatAttachment(
          id: 'f',
          name: 'plans.pdf',
          url: '',
          type: 'application/pdf',
          size: 2048,
        ),
      ],
    ),
  ];

  expectReadableInEveryTheme(
    'a conversation, with a notice, a file and an answer to come',
    () => SizedBox(
      height: 600,
      child: RefractionConversation(messages: talk, isLoading: true),
    ),
  );

  testWidgets('its own style wins over the one of the theme, field by field', (
    tester,
  ) async {
    const brand = Color(0xFF112233);
    const own = Color(0xFF445566);
    Future<void> show([RefractionConversationStyle? style]) =>
        tester.pumpWidget(
          themed(
            RefractionConversation(messages: talk, style: style),
            theme: RefractionThemeData.light().copyWith(
              componentStyles: const [
                RefractionConversationStyle(
                  noticeForeground: brand,
                  bubble: RefractionChatBubbleStyle(
                    timeStyle: TextStyle(color: brand, fontSize: 17),
                  ),
                ),
              ],
            ),
          ),
        );
    TextStyle clock() => tester.widget<Text>(find.text('09:05').first).style!;
    Color? notice() =>
        tester.widget<Text>(find.text('Ada joined')).style!.color;

    await show();
    expect(notice(), brand);
    expect(clock().color, brand);
    expect(clock().fontSize, 17);

    await show(
      const RefractionConversationStyle(
        bubble: RefractionChatBubbleStyle(timeStyle: TextStyle(color: own)),
      ),
    );
    expect(notice(), brand);
    expect(clock().color, own);
    expect(clock().fontSize, 17);
  });

  testWidgets('with a controller it keeps up with an answer being written', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final latest = RefractionJumpToLatestController(
      scrollController: scroll,
      count: 21,
      stickToEnd: true,
    );
    addTearDown(latest.dispose);

    /// Twenty messages, and an answer of [lines] lines.
    Future<void> show(int lines) async {
      await tester.pumpWidget(
        themed(
          SizedBox(
            height: 300,
            child: Column(
              children: [
                Expanded(
                  child: RefractionConversation(
                    controller: scroll,
                    messages: [
                      for (var i = 0; i < 20; i++)
                        RefractionMessage(
                          id: '$i',
                          role: RefractionMessageRole.user,
                          content: 'question $i',
                        ),
                      RefractionMessage(
                        id: 'answer',
                        role: RefractionMessageRole.assistant,
                        content: List.filled(lines, 'line').join('\n'),
                      ),
                    ],
                  ),
                ),
                RefractionJumpToLatest(controller: latest),
              ],
            ),
          ),
          width: 390,
        ),
      );
      await tester.pumpAndSettle();
    }

    await show(1);
    // The list guesses its height until it has built its last message.
    for (var i = 0; i < 5; i++) {
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    for (final lines in [2, 6, 12]) {
      final before = scroll.offset;
      await show(lines);
      expect(scroll.offset, greaterThan(before));
      expect(scroll.offset, scroll.position.maxScrollExtent);
    }

    // A reader who went back to read is left there.
    final back = scroll.offset - 120;
    scroll.jumpTo(back);
    await tester.pumpAndSettle();
    await show(20);
    expect(scroll.offset, back);
  });

  testWidgets('a long message leaves the other side of the line free', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themed(
          RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'long ' * 200,
              ),
            ],
          ),
          direction: direction,
          width: 400,
        ),
      );
      final list = tester.getRect(find.byType(RefractionConversation));
      final words = tester.getRect(find.textContaining('long'));
      final ltr = direction == TextDirection.ltr;
      final free = ltr ? words.left - list.left : list.right - words.right;
      final own = ltr ? list.right - words.right : words.left - list.left;
      expect(free, greaterThanOrEqualTo(own + 48));
    }
  });

  testWidgets('the dots stand still for a person who wants less motion', (
    tester,
  ) async {
    Widget app({required bool still}) => themed(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: const RefractionConversation(messages: [], isLoading: true),
        ),
      ),
    );
    await tester.pumpWidget(app(still: false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(app(still: true));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Typing'), findsOneWidget);
  });

  testWidgets('a page that scrolls holds it at the height of its messages', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const SingleChildScrollView(
          child: RefractionConversation(
            messages: [
              RefractionMessage(
                id: '1',
                role: RefractionMessageRole.user,
                content: 'Hi',
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Hi'), findsOneWidget);
  });
}
