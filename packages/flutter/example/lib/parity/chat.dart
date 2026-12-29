import 'dart:async';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

DateTime _at(int minute) => DateTime(2024, 3, 5, 9, minute);

const _me = RefractionChatAuthor(id: 'user', name: 'Grace Hopper');
const _assistant = RefractionChatAuthor(id: 'assistant', name: 'Ada Lovelace');

RefractionChatMessage _message(
  String id,
  int minute,
  bool own,
  String content, {
  String? parentId,
  String? replyToId,
  bool edited = false,
  List<RefractionThreadMessageReaction> reactions = const [],
}) => RefractionChatMessage(
  id: id,
  conversationId: 'c1',
  role: own ? RefractionMessageRole.user : RefractionMessageRole.assistant,
  author: own ? _me : _assistant,
  content: content,
  timestamp: _at(minute),
  parentId: parentId,
  replyToId: replyToId,
  edited: edited,
  reactions: reactions,
);

class _Broken implements RefractionChatTransport {
  @override
  String get name => 'broken';

  @override
  Stream<RefractionChatChunk> send(RefractionChatSendContext context) =>
      Stream.error('The server did not answer.');
}

class _Slow implements RefractionChatTransport {
  @override
  String get name => 'slow';

  @override
  Stream<RefractionChatChunk> send(RefractionChatSendContext context) =>
      StreamController<RefractionChatChunk>().stream;
}

RefractionConversationController _seed([
  RefractionChatTransport? transport,
]) => RefractionConversationController(
  transport: transport,
  conversations: [
    RefractionConversationEntry(
      id: 'c1',
      title: 'Quarterly figures',
      createdAt: _at(0),
      updatedAt: _at(9),
    ),
    RefractionConversationEntry(
      id: 'c2',
      title: 'Release notes',
      createdAt: _at(0),
      updatedAt: _at(0),
    ),
  ],
  messages: {
    'c1': [
      _message('m1', 5, true, 'Are the figures ready?'),
      _message(
        'm2',
        6,
        false,
        'Here is what I have.\n\n- **Totals** agree\n- One `ledger` row is open',
        reactions: const [
          RefractionThreadMessageReaction(
            emoji: '👍',
            count: 2,
            userReacted: true,
          ),
        ],
      ),
      _message(
        'm3',
        7,
        true,
        'Which row?',
        parentId: 'm2',
        replyToId: 'm2',
        edited: true,
      ),
      _message(
        'm4',
        8,
        false,
        'The last one.',
        parentId: 'm2',
        replyToId: 'm3',
      ),
    ],
  },
  activeConversationId: 'c1',
  currentUser: _me,
  assistant: _assistant,
);

class _Frame extends StatefulWidget {
  const _Frame({required this.make, this.list = true});

  final RefractionConversationController Function() make;
  final bool list;

  @override
  State<_Frame> createState() => _FrameState();
}

class _FrameState extends State<_Frame> {
  late final _conversation = widget.make();

  @override
  void dispose() {
    _conversation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 700,
    child: RefractionChat(
      conversation: _conversation,
      showConversationList: widget.list,
      slashCommands: const [
        RefractionSlashCommand(
          id: 'sum',
          label: 'summarise',
          description: 'Shorten the thread',
        ),
        RefractionSlashCommand(
          id: 'fix',
          label: 'fix',
          description: 'Correct the spelling',
        ),
      ],
      mentions: RefractionChatMention.among(const [
        RefractionChatMention(id: 'al', label: 'Ada Lovelace'),
        RefractionChatMention(id: 'gh', label: 'Grace Hopper'),
      ]),
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'full': (context) => const _Frame(make: _seed),
  'plain': (context) => const _Frame(make: _seed, list: false),
  'empty': (context) => _Frame(
    make: () => RefractionConversationController(
      currentUser: _me,
      assistant: _assistant,
    ),
  ),
  'error': (context) => _Frame(make: () => _seed(_Broken()), list: false),
  'streaming': (context) => _Frame(make: () => _seed(_Slow()), list: false),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: _Frame(make: _seed),
  ),
};
