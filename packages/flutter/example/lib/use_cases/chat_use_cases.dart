import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Repeats what it is told, a word at a time, so that the gallery needs no
/// backend.
class _EchoTransport implements RefractionChatTransport {
  @override
  String get name => 'echo';

  @override
  Stream<RefractionChatChunk> send(RefractionChatSendContext context) async* {
    final answer =
        'You said: **${context.message.content}**\n\n'
        'I can write *markdown*, `code` and lists.';
    await Future<void>.delayed(const Duration(milliseconds: 600));
    for (final word in answer.split(' ')) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      yield RefractionChatChunk(delta: '$word ');
    }
  }
}

const _you = RefractionChatAuthor(id: 'user', name: 'You');
const _assistant = RefractionChatAuthor(id: 'assistant', name: 'Assistant');
final _day = DateTime(2026, 5, 27, 9);

RefractionChatMessage _message(
  String id,
  String content, {
  required int minute,
  bool own = false,
  String? parentId,
  RefractionMessageStatus status = RefractionMessageStatus.sent,
  List<RefractionThreadMessageReaction> reactions = const [],
  List<RefractionChatAttachment> attachments = const [],
}) => RefractionChatMessage(
  id: id,
  conversationId: 'c1',
  role: own ? RefractionMessageRole.user : RefractionMessageRole.assistant,
  author: own ? _you : _assistant,
  content: content,
  timestamp: _day.add(Duration(minutes: minute)),
  parentId: parentId,
  replyToId: parentId,
  status: status,
  reactions: reactions,
  attachments: attachments,
);

RefractionConversationController _talk() => RefractionConversationController(
  transport: _EchoTransport(),
  conversations: [
    RefractionConversationEntry(
      id: 'c1',
      title: 'Rotate an API key',
      createdAt: _day,
      updatedAt: _day.add(const Duration(minutes: 5)),
    ),
    RefractionConversationEntry(
      id: 'c2',
      title: 'Plan the release notes',
      createdAt: _day,
      updatedAt: _day,
    ),
  ],
  messages: {
    'c1': [
      _message('m1', 'How do I rotate an API key?', minute: 0, own: true),
      _message(
        'm2',
        'Two steps:\n\n1. Create a **new** key.\n2. Delete the old one with '
            '`keys revoke`.\n\nThe [guide](https://example.com) has the rest.',
        minute: 1,
        reactions: const [
          RefractionThreadMessageReaction(
            emoji: '👍',
            count: 2,
            userReacted: true,
          ),
        ],
        attachments: const [
          RefractionChatAttachment(
            id: 'a1',
            name: 'key-rotation.pdf',
            url: '',
            type: 'application/pdf',
            size: 48211,
          ),
        ],
      ),
      _message(
        'm3',
        'Does the old one still work meanwhile?',
        minute: 2,
        own: true,
        parentId: 'm2',
      ),
      _message('m4', 'Yes, until you delete it.', minute: 3, parentId: 'm2'),
    ],
  },
);

/// Keeps one conversation for as long as the story shows.
class _ChatStory extends StatefulWidget {
  const _ChatStory({required this.create, required this.builder});

  final RefractionConversationController Function() create;
  final Widget Function(RefractionConversationController conversation) builder;

  @override
  State<_ChatStory> createState() => _ChatStoryState();
}

class _ChatStoryState extends State<_ChatStory> {
  late final _conversation = widget.create();

  @override
  void dispose() {
    _conversation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 640, child: widget.builder(_conversation));
}

@widgetbook.UseCase(name: 'Default', type: RefractionChat)
Widget defaultChatUseCase(BuildContext context) => _ChatStory(
  create: _talk,
  builder: (conversation) => RefractionChat(
    conversation: conversation,
    slashCommands: const [
      RefractionSlashCommand(
        id: 'summarize',
        label: 'summarize',
        description: 'Sum up what was said',
        icon: Icon(Icons.short_text),
        insertText: 'Sum up what we said.',
      ),
    ],
    mentions: RefractionChatMention.among(const [
      RefractionChatMention(id: 'ada', label: 'Ada'),
      RefractionChatMention(id: 'lin', label: 'Lin'),
    ]),
  ),
);

/// Answers stand in a panel of their own; in a narrow place it covers the
/// messages.
@widgetbook.UseCase(name: 'Open thread', type: RefractionChat)
Widget threadChatUseCase(BuildContext context) => _ChatStory(
  create: () => _talk()
    ..setThreadingMode(RefractionThreadingMode.panel)
    ..replyTo('m4'),
  builder: (conversation) => RefractionChat(conversation: conversation),
);

@widgetbook.UseCase(name: 'Empty', type: RefractionChat)
Widget emptyChatUseCase(BuildContext context) => _ChatStory(
  create: () => RefractionConversationController(transport: _EchoTransport()),
  builder: (conversation) => RefractionChat(
    conversation: conversation,
    showConversationList: false,
    showModeToggle: false,
  ),
);

/// An answer that failed and one that is on its way.
@widgetbook.UseCase(name: 'Failed and typing', type: RefractionChat)
Widget failedChatUseCase(BuildContext context) => _ChatStory(
  create: () => _talk()
    ..appendMessage(
      _message('m5', '', minute: 6, status: RefractionMessageStatus.error),
    )
    ..appendMessage(
      _message('m6', '', minute: 7, status: RefractionMessageStatus.streaming),
    ),
  builder: (conversation) => RefractionChat(conversation: conversation),
);

@widgetbook.UseCase(name: 'Branded', type: RefractionChat)
Widget brandedChatUseCase(BuildContext context) => _ChatStory(
  create: _talk,
  builder: (conversation) => RefractionChat(
    conversation: conversation,
    style: RefractionChatStyle(
      background: const Color(0xFFF7F4EC),
      foreground: const Color(0xFF1C2B21),
      borderColor: const Color(0xFFD5CDB9),
      borderRadius: BorderRadius.circular(20),
      listBackground: const Color(0xFFECE6D8),
      linkColor: const Color(0xFF1E5B3A),
      bubble: RefractionChatBubbleStyle(
        background: const Color(0xFF1E5B3A),
        foreground: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      composer: const RefractionComposerStyle(
        background: Colors.white,
        sendBackground: Color(0xFF1E5B3A),
      ),
    ),
  ),
);
