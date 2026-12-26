import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionMessageRow)
Widget defaultMessageRow(BuildContext context) => const _Conversation();

/// Every part of a row with a brand's look, from its style alone.
@widgetbook.UseCase(name: 'Branded', type: RefractionMessageRow)
Widget brandedMessageRow(BuildContext context) {
  final colors = context.refractionTheme.colors;
  return RefractionMessageRow(
    authorName: 'Ana Silva',
    avatar: const RefractionAvatar(fallbackText: 'Ana Silva', size: 36),
    timestamp: '10:42',
    body: const Text('The new pages are ready to read.'),
    highlighted: true,
    actions: [
      RefractionMessageAction(
        icon: const Icon(Icons.reply),
        label: 'Reply',
        onSelected: () {},
      ),
      RefractionMessageAction(
        icon: const Icon(Icons.delete_outline),
        label: 'Delete',
        destructive: true,
        onSelected: () {},
      ),
    ],
    style: RefractionMessageRowStyle(
      background: colors.primary.withValues(alpha: 0.06),
      avatarBorderRadius: BorderRadius.circular(8),
      highlightBorderWidth: 5,
      toolbarForeground: colors.primaryText,
      toolbarBorderWidth: 2,
    ),
  );
}

typedef _Message = ({String author, DateTime at, String text});

/// A conversation where the messages of one person stand together.
class _Conversation extends StatefulWidget {
  const _Conversation();

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  static const _me = 'Sam Lee';

  /// Messages further apart than this do not stand together.
  static const _together = Duration(minutes: 5);

  final _messages = <_Message>[
    (
      author: 'Ana Silva',
      at: DateTime(2026, 1, 5, 10, 42),
      text: 'The new pages are ready to read.',
    ),
    (
      author: 'Ana Silva',
      at: DateTime(2026, 1, 5, 10, 43),
      text: 'The second one is long. Start with the table at its end.',
    ),
    (
      author: _me,
      at: DateTime(2026, 1, 5, 10, 50),
      text: 'Thank you, I will read them today.',
    ),
  ];
  bool _liked = true;

  bool _continues(int index) {
    if (index == 0) return false;
    final before = _messages[index - 1];
    final message = _messages[index];
    return message.author == before.author &&
        message.at.difference(before.at) < _together;
  }

  static String _clock(DateTime at) =>
      '${at.hour}:${at.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, message) in _messages.indexed)
        RefractionMessageRow(
          key: ValueKey(message),
          authorName: message.author,
          avatar: RefractionAvatar(fallbackText: message.author, size: 36),
          timestamp: _clock(message.at),
          body: Text(message.text),
          continuation: _continues(i),
          outgoing: message.author == _me,
          status: message.author == _me ? const Text('Read') : null,
          footer: i == 1
              ? RefractionReactionBar(
                  reactions: [
                    RefractionReaction(
                      id: 'like',
                      icon: const Icon(Icons.thumb_up_outlined),
                      count: _liked ? 2 : 1,
                      userReacted: _liked,
                    ),
                  ],
                  onToggle: (_) => setState(() => _liked = !_liked),
                )
              : null,
          actions: [
            RefractionMessageAction(
              icon: const Icon(Icons.reply),
              label: 'Reply',
              onSelected: () {},
            ),
            RefractionMessageAction(
              icon: const Icon(Icons.add_reaction_outlined),
              label: 'Add a reaction',
              onSelected: () {},
            ),
            RefractionMessageAction(
              icon: const Icon(Icons.copy),
              label: 'Copy',
              onSelected: () {},
            ),
            if (message.author == _me)
              RefractionMessageAction(
                icon: const Icon(Icons.delete_outline),
                label: 'Delete',
                destructive: true,
                onSelected: () => setState(() => _messages.removeAt(i)),
              ),
          ],
        ),
    ],
  );
}
