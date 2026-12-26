import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import './../dev_tools/preview_canvas.dart';

/// Answers a word at a time, as a model would.
class _DemoTransport implements RefractionChatTransport {
  @override
  String get name => 'demo';

  @override
  Stream<RefractionChatChunk> send(RefractionChatSendContext context) async* {
    final answer =
        'You asked: **${context.message.content}**\n\n'
        '- Reply to a message to open its thread.\n'
        '- Type `/` for commands, `@` for people and `:` for emoji.';
    await Future<void>.delayed(const Duration(milliseconds: 600));
    for (final word in answer.split(' ')) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      yield RefractionChatChunk(delta: '$word ');
    }
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _conversation = RefractionConversationController(
    transport: _DemoTransport(),
  );

  @override
  void dispose() {
    _conversation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PreviewCanvas(
    title: 'Chat',
    description:
        'A whole chat with an assistant: conversations, threads, reactions '
        'and a field that writes markdown.',
    fill: true,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: RefractionChat(
        conversation: _conversation,
        slashCommands: const [
          RefractionSlashCommand(
            id: 'summarize',
            label: 'summarize',
            description: 'Sum up what was said',
            insertText: 'Sum up what we said.',
          ),
        ],
        mentions: RefractionChatMention.among(const [
          RefractionChatMention(id: 'ada', label: 'Ada'),
          RefractionChatMention(id: 'lin', label: 'Lin'),
        ]),
      ),
    ),
  );
}
