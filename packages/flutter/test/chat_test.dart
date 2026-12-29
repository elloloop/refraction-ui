import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

const _sam = RefractionChatAuthor(id: 'user', name: 'Sam');
const _bot = RefractionChatAuthor(id: 'assistant', name: 'Assistant');

RefractionChatMessage _message(
  String id,
  String content, {
  bool own = false,
  int minute = 0,
  String? parentId,
  RefractionMessageStatus status = RefractionMessageStatus.sent,
  List<RefractionThreadMessageReaction> reactions = const [],
  List<RefractionChatAttachment> attachments = const [],
  String? error,
  bool edited = false,
}) => RefractionChatMessage(
  id: id,
  conversationId: 'c1',
  role: own ? RefractionMessageRole.user : RefractionMessageRole.assistant,
  author: own ? _sam : _bot,
  content: content,
  timestamp: DateTime(2026, 1, 1, 9, minute),
  parentId: parentId,
  replyToId: parentId,
  status: status,
  reactions: reactions,
  attachments: attachments,
  error: error,
  edited: edited,
);

/// A question, its answer and a reply to that.
final _talk = [
  _message('m1', 'How do I rotate a key?', own: true),
  _message(
    'm2',
    'Make a **new** one first.',
    minute: 1,
    reactions: const [
      RefractionThreadMessageReaction(
        emoji: '👍',
        count: 2,
        userReacted: false,
      ),
    ],
  ),
  _message('m3', 'And then?', own: true, minute: 2, parentId: 'm2'),
];

RefractionConversationController _store([
  List<RefractionChatMessage>? messages,
  RefractionChatTransport? transport,
]) {
  final day = DateTime(2026, 1, 1, 9);
  final store = RefractionConversationController(
    transport: transport,
    currentUser: _sam,
    conversations: [
      RefractionConversationEntry(
        id: 'c1',
        title: 'Keys',
        createdAt: day,
        updatedAt: day,
      ),
    ],
    messages: {'c1': messages ?? _talk},
  );
  addTearDown(store.dispose);
  return store;
}

class _Transport implements RefractionChatTransport {
  StreamController<RefractionChatChunk>? answer;

  @override
  String get name => 'test';

  @override
  Stream<RefractionChatChunk> send(RefractionChatSendContext context) =>
      (answer = StreamController<RefractionChatChunk>()).stream;
}

Future<void> _pump(
  WidgetTester tester,
  RefractionChat chat, {
  Size size = const Size(1000, 700),
  RefractionThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(themed(chat, theme: theme, direction: direction));
  await tester.pump();
}

/// The words in the field of the composer that comes last.
TextEditingController _field(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField).last).controller!;

BoxDecoration _boxAround(WidgetTester tester, Finder finder) => tester
    .widgetList<Container>(
      find.ancestor(of: finder, matching: find.byType(Container)),
    )
    .map((box) => box.decoration)
    .whereType<BoxDecoration>()
    .firstWhere((box) => box.color != null);

/// Types [text] in the last field, or selects all of it.
Future<void> _type(
  WidgetTester tester,
  String text, {
  bool selected = false,
}) async {
  await tester.showKeyboard(find.byType(TextField).last);
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection(
        baseOffset: selected ? 0 : text.length,
        extentOffset: text.length,
      ),
    ),
  );
  await tester.pump();
}

final _send = findLineIcon(RefractionIcons.arrowUp);
final _close = find.ancestor(
  of: findLineIcon(RefractionIcons.close),
  matching: find.byType(RefractionIconButton),
);

void main() {
  group('messages', () {
    testWidgets('an answer has a face, one of the reader is a bubble', (
      tester,
    ) async {
      await _pump(tester, RefractionChat(conversation: _store()));

      expect(find.byType(RefractionAvatar), findsOneWidget);
      final theme = RefractionThemeData.minimalLight();
      final question = find.textContaining('rotate', findRichText: true);
      expect(_boxAround(tester, question).color, theme.colors.primarySoft);
      expect(
        tester.getTopLeft(question).dx,
        greaterThan(
          tester
              .getTopLeft(
                find.textContaining('Make a new', findRichText: true).last,
              )
              .dx,
        ),
      );
    });

    testWidgets('emoji are drawn as pictures where that is asked', (
      tester,
    ) async {
      final drawn = <String>{};
      await _pump(
        tester,
        RefractionChat(
          conversation: _store([_message('m1', 'Done \u{1F389}', minute: 1)]),
          emojiRenderer: (context, entry, size) {
            drawn.add(entry.emoji);
            return SizedBox.square(dimension: size);
          },
        ),
      );
      expect(drawn, {'\u{1F389}'});
    });

    testWidgets('currentUserId decides whose are bubbles', (tester) async {
      await _pump(
        tester,
        RefractionChat(conversation: _store(), currentUserId: 'assistant'),
      );
      expect(find.byType(RefractionAvatar), findsNWidgets(2));
    });

    testWidgets('nothing yet says so, or shows what the app gives', (
      tester,
    ) async {
      final store = _store([]);
      await _pump(tester, RefractionChat(conversation: store));
      expect(find.text('No messages yet. Say hello 👋'), findsOneWidget);
      await _pump(
        tester,
        RefractionChat(conversation: store, emptyState: const Text('Ask me')),
      );
      expect(find.text('Ask me'), findsOneWidget);
      expect(find.textContaining('No messages yet'), findsNothing);
    });

    testWidgets('one that failed says why, one that was edited says so', (
      tester,
    ) async {
      await _pump(
        tester,
        RefractionChat(
          conversation: _store([
            _message('m1', 'Hello', own: true, edited: true),
            _message(
              'm2',
              '',
              minute: 1,
              status: RefractionMessageStatus.error,
              error: 'No connection',
            ),
          ]),
        ),
      );
      expect(find.text('(edited)'), findsOneWidget);
      expect(find.text('No connection'), findsOneWidget);
    });

    testWidgets('dots stand for an answer on its way', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        RefractionChat(
          conversation: _store([
            _message('m1', '', status: RefractionMessageStatus.streaming),
          ]),
        ),
      );
      expect(find.bySemanticsLabel('Assistant is typing'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a reaction is added from the emojis under React', (
      tester,
    ) async {
      final store = _store();
      await _pump(tester, RefractionChat(conversation: store));
      await hover(tester, find.text('Assistant').first);
      // The newest message is the reader's own; this is the one before it.
      await tester.tap(find.text('React').at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('🎉'));
      await tester.pumpAndSettle();

      final reacted = store.messages
          .expand((message) => message.reactions)
          .where((reaction) => reaction.emoji == '🎉');
      expect(reacted.single.userReacted, isTrue);
      expect(find.text('🙏'), findsNothing, reason: 'the emojis are closed');
    });

    testWidgets('Escape closes the emojis', (tester) async {
      await _pump(tester, RefractionChat(conversation: _store()));
      await tester.tap(find.text('React').first);
      await tester.pumpAndSettle();
      expect(find.text('🙏'), findsOneWidget);
      Focus.of(tester.element(find.text('React').first)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('🙏'), findsNothing);
    });

    testWidgets('only the reader can edit and delete their own', (
      tester,
    ) async {
      final store = _store([_message('m1', 'Helo', own: true)]);
      await _pump(tester, RefractionChat(conversation: store));
      await tester.tap(find.text('Edit'));
      await tester.pump();
      final field = find.byType(TextField).first;
      await tester.enterText(field, 'Hello');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(store.messages.single.content, 'Hello');
      expect(find.text('Save'), findsNothing);

      await tester.tap(find.text('Edit'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'Something else');
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(store.messages.single.content, 'Hello');

      await tester.tap(find.text('Delete'));
      await tester.pump();
      expect(store.messages, isEmpty);

      store.appendMessage(_message('m2', 'An answer'));
      await tester.pump();
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('Enter while a word is composed does not save', (tester) async {
      final store = _store([_message('m1', 'Helo', own: true)]);
      await _pump(tester, RefractionChat(conversation: store));
      await tester.tap(find.text('Edit'));
      await tester.pump();
      await tester.showKeyboard(find.byType(TextField).first);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'にほん',
          selection: TextSelection.collapsed(offset: 3),
          composing: TextRange(start: 0, end: 3),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.text('Save'), findsOneWidget);
      expect(store.messages.single.content, 'Helo');
    });

    testWidgets('the field of an edit is as wide as a bubble may be', (
      tester,
    ) async {
      final store = _store([_message('m1', 'Hi', own: true)]);
      await _pump(tester, RefractionChat(conversation: store));
      await tester.tap(find.text('Edit'));
      await tester.pump();
      final row = tester.getSize(find.byType(ListView).last).width;
      final field = tester.getSize(find.byType(RefractionTextarea)).width;
      // Four fifths of the message, which has room at both of its sides.
      expect(field, lessThan(row * 0.8));
      expect(field, greaterThan(row * 0.7));
    });

    testWidgets('a Latin name reads from left to right in any app', (
      tester,
    ) async {
      await _pump(
        tester,
        RefractionChat(conversation: _store()),
        direction: TextDirection.rtl,
      );
      final names = tester.widgetList<Text>(find.text('Assistant'));
      expect(names, isNotEmpty);
      for (final name in names) {
        expect(name.textDirection, TextDirection.ltr);
        expect(name.textAlign, TextAlign.right);
      }
    });

    testWidgets('a pressed attachment is handed over', (tester) async {
      final pressed = <String>[];
      await _pump(
        tester,
        RefractionChat(
          conversation: _store([
            _message(
              'm1',
              'Here it is',
              attachments: const [
                RefractionChatAttachment(
                  id: 'a1',
                  name: 'plan.pdf',
                  url: 'https://example.com/plan.pdf',
                  type: 'application/pdf',
                  size: 2048,
                ),
              ],
            ),
          ]),
          onAttachmentTap: (attachment) => pressed.add(attachment.id),
        ),
      );
      await tester.tap(find.text('plan.pdf'));
      expect(pressed, ['a1']);
    });
  });

  group('threads', () {
    testWidgets('open beside the messages, and take a reply', (tester) async {
      final store = _store();
      await _pump(tester, RefractionChat(conversation: store));
      await tester.tap(find.text('1 reply'));
      await tester.pumpAndSettle();
      expect(find.text('Thread · 1 reply'), findsOneWidget);
      expect(find.text('Keys'), findsWidgets);

      await _type(tester, 'Then delete the old one');
      await tester.tap(_send.last);
      await tester.pump();
      expect(store.messages.last.parentId, 'm2');
      expect(find.text('Thread · 2 replies'), findsOneWidget);

      await tester.tap(_close.last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Thread ·'), findsNothing);
    });

    testWidgets('cover the messages where both do not fit', (tester) async {
      final store = _store();
      await _pump(
        tester,
        RefractionChat(conversation: store),
        size: const Size(600, 700),
      );
      store.openThread('m2');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final title = find.text('Thread · 1 reply');
      expect(tester.getTopLeft(title).dx, lessThan(40));
      expect(find.text('+ New chat').hitTestable(), findsNothing);
    });

    testWidgets('a reply names whom it is for, until it is for all', (
      tester,
    ) async {
      final store = _store();
      await _pump(tester, RefractionChat(conversation: store));
      store.replyTo('m3');
      await tester.pumpAndSettle();
      expect(find.text('Replying to Sam'), findsOneWidget);
      await tester.tap(find.text('Reply to thread instead'));
      await tester.pumpAndSettle();
      expect(find.text('Replying to Sam'), findsNothing);
      expect(store.openThreadRootId, 'm2');
    });

    testWidgets('inline, an answer quotes its question', (tester) async {
      final store = _store();
      await _pump(tester, RefractionChat(conversation: store));
      // Over the message, and in the quote above its answer.
      expect(find.text('Assistant'), findsNWidgets(2));
      await tester.tap(find.text('Threads'));
      await tester.pumpAndSettle();
      expect(store.threadingMode, RefractionThreadingMode.panel);
      expect(find.text('Assistant'), findsOneWidget);
      expect(find.textContaining('And then', findRichText: true), findsNothing);
    });
  });

  group('conversations', () {
    testWidgets('are chosen, begun and deleted in the list', (tester) async {
      final store = _store();
      await _pump(tester, RefractionChat(conversation: store));
      await tester.tap(find.text('+ New chat'));
      await tester.pump();
      expect(store.conversations, hasLength(2));
      expect(store.activeConversationId, isNot('c1'));

      await tester.tap(find.text('Keys'));
      await tester.pump();
      expect(store.activeConversationId, 'c1');

      await tester.tap(_close.last);
      await tester.pump();
      expect(store.conversations, hasLength(1));
    });

    testWidgets('the list and the choice of threads can be left out', (
      tester,
    ) async {
      await _pump(
        tester,
        RefractionChat(
          conversation: _store(),
          showConversationList: false,
          showModeToggle: false,
        ),
      );
      expect(find.text('+ New chat'), findsNothing);
      expect(find.text('Threads'), findsNothing);
    });
  });

  group('the field', () {
    testWidgets('sends, shows the stop button, and offers another try', (
      tester,
    ) async {
      final transport = _Transport();
      final store = _store([], transport);
      await _pump(tester, RefractionChat(conversation: store));
      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.pump();
      await tester.tap(_send);
      await tester.pump();
      expect(store.messages.first.content, 'Hello');
      expect(_field(tester).text, isEmpty);
      expect(findLineIcon(RefractionIcons.stop), findsOneWidget);

      transport.answer!.addError(Exception('No connection'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Retry'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(store.isBusy, isTrue);
      store.stop();
      await tester.pump();
    });

    testWidgets('writes markdown with its buttons', (tester) async {
      await _pump(tester, RefractionChat(conversation: _store([])));
      await tester.tap(findLineIcon(RefractionIcons.chatBold));
      await tester.pump();
      expect(_field(tester).text, '**bold**');

      await _type(tester, 'one\ntwo', selected: true);
      await tester.tap(findLineIcon(RefractionIcons.chatBulletList));
      await tester.pump();
      expect(_field(tester).text, '- one\n- two');

      await _type(tester, 'docs', selected: true);
      await tester.tap(findLineIcon(RefractionIcons.link));
      await tester.pump();
      expect(_field(tester).text, '[docs](url)');
      expect(_field(tester).selection.baseOffset, 7, reason: 'at the address');
    });

    testWidgets('has no such buttons when it should not', (tester) async {
      await _pump(
        tester,
        RefractionChat(conversation: _store([]), composerToolbar: false),
      );
      expect(findLineIcon(RefractionIcons.chatBold), findsNothing);
      expect(findLineIcon(RefractionIcons.paperclip), findsNothing);
    });

    testWidgets('the keys write markdown also without the buttons', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      await _pump(
        tester,
        RefractionChat(conversation: _store([]), composerToolbar: false),
      );
      await _type(tester, 'docs', selected: true);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(_field(tester).text, '**docs**');
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('an emoji is found however its name is written', (
      tester,
    ) async {
      await _pump(tester, RefractionChat(conversation: _store([])));
      await tester.enterText(find.byType(TextField), ':ROCKET');
      await tester.pumpAndSettle();
      expect(find.text(':rocket:'), findsOneWidget);
    });

    testWidgets('the words of the messages can be selected', (tester) async {
      await _pump(tester, RefractionChat(conversation: _store()));
      expect(find.byType(SelectionArea), findsWidgets);
    });

    testWidgets('a long name stays on the line of its time', (tester) async {
      await _pump(
        tester,
        RefractionChat(
          conversation: _store([_message('m1', 'Hi', minute: 1)]),
          showConversationList: false,
        ),
        size: const Size(200, 700),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a command writes its text, or runs', (tester) async {
      final ran = <String>[];
      await _pump(
        tester,
        RefractionChat(
          conversation: _store([]),
          slashCommands: const [
            RefractionSlashCommand(
              id: 'summary',
              label: 'summary',
              insertText: 'Summarize this: ',
            ),
            RefractionSlashCommand(id: 'clear', label: 'clear'),
          ],
          onSlashCommand: (command) => ran.add(command.id),
        ),
      );
      await tester.enterText(find.byType(TextField), '/sum');
      await tester.pumpAndSettle();
      await tester.tap(find.text('summary'));
      await tester.pumpAndSettle();
      expect(_field(tester).text, 'Summarize this: ');
      expect(ran, isEmpty);

      await tester.enterText(find.byType(TextField), '/cl');
      await tester.pumpAndSettle();
      await tester.tap(find.text('clear'));
      await tester.pumpAndSettle();
      expect(_field(tester).text, isEmpty);
      expect(ran, ['clear']);
    });

    testWidgets('a name is followed by a space, an emoji is itself', (
      tester,
    ) async {
      await _pump(
        tester,
        RefractionChat(
          conversation: _store([]),
          mentions: RefractionChatMention.among(const [
            RefractionChatMention(id: 'ada', label: 'Ada'),
            RefractionChatMention(id: 'lin', label: 'Lin'),
          ]),
        ),
      );
      await tester.enterText(find.byType(TextField), '@ad');
      await tester.pumpAndSettle();
      expect(find.text('Lin'), findsNothing);
      await tester.tap(find.text('Ada'));
      await tester.pumpAndSettle();
      expect(_field(tester).text, '@Ada ');

      await tester.enterText(find.byType(TextField), ':rocket');
      await tester.pumpAndSettle();
      await tester.tap(find.text(':rocket:'));
      await tester.pumpAndSettle();
      expect(_field(tester).text, '🚀');
    });

    testWidgets('sends the files that the app let the reader pick', (
      tester,
    ) async {
      final store = _store([]);
      await _pump(
        tester,
        RefractionChat(
          conversation: store,
          onAttachRequested: () async => const [
            RefractionChatAttachment(
              id: 'a1',
              name: 'plan.pdf',
              url: 'file://plan.pdf',
              type: 'application/pdf',
            ),
          ],
        ),
      );
      await tester.tap(findLineIcon(RefractionIcons.paperclip));
      await tester.pumpAndSettle();
      expect(find.text('plan.pdf'), findsOneWidget);
      await tester.tap(_send);
      await tester.pump();
      expect(store.messages.single.attachments.single.id, 'a1');
    });
  });

  group('style', () {
    const own = Color(0xFF112233);
    const themeColor = Color(0xFF445566);

    testWidgets('the widget wins over the theme, the theme over tokens', (
      tester,
    ) async {
      final theme = RefractionThemeData.light().copyWith(
        componentStyles: const [
          RefractionChatStyle(listBackground: themeColor, listWidth: 260),
        ],
      );
      Color listColor() => tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: find.text('+ New chat'),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((box) => box.border is BorderDirectional)
          .color!;

      await _pump(tester, RefractionChat(conversation: _store()), theme: theme);
      expect(listColor(), themeColor);
      await _pump(
        tester,
        RefractionChat(
          conversation: _store(),
          style: const RefractionChatStyle(listBackground: own),
        ),
        theme: theme,
      );
      expect(listColor(), own);
      expect(
        tester
            .getSize(find.widgetWithText(RefractionButton, '+ New chat'))
            .width,
        260 - 16,
        reason: 'the width still comes from the theme',
      );
    });
  });

  testWidgets('the columns are mirrored from right to left', (tester) async {
    await _pump(
      tester,
      RefractionChat(conversation: _store()),
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getCenter(find.text('+ New chat')).dx, greaterThan(500));
  });

  expectReadableInEveryTheme(
    'a chat with an open thread',
    () => SizedBox(
      height: 680,
      child: RefractionChat(
        conversation: _store([
          ..._talk,
          _message(
            'm4',
            'See [the guide](https://example.com) and `rotate()`.',
            minute: 3,
            status: RefractionMessageStatus.error,
          ),
        ])..replyTo('m3'),
      ),
    ),
    size: const Size(1100, 700),
  );
}
