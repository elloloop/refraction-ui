import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Every press sends one up. The controller takes it off when it has faded.
@widgetbook.UseCase(name: 'Interactive', type: RefractionFloatingReactions)
Widget floatingReactionsInteractiveUseCase(BuildContext context) =>
    const _Call();

class _Call extends StatefulWidget {
  const _Call();

  @override
  State<_Call> createState() => _CallState();
}

class _CallState extends State<_Call> {
  static const _emojis = ['👋', '❤️', '🎉', '😂', '👏'];

  final _reactions = RefractionFloatingReactionsController();

  @override
  void dispose() {
    _reactions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      SizedBox(
        height: 240,
        width: double.infinity,
        child: ColoredBox(
          color: context.refractionTheme.colors.muted,
          child: ListenableBuilder(
            listenable: _reactions,
            builder: (context, _) =>
                RefractionFloatingReactions(reactions: _reactions.reactions),
          ),
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (lane, emoji) in _emojis.indexed)
            RefractionIconButton(
              icon: Text(emoji),
              label: 'Send $emoji',
              onPressed: () => _reactions.emit(emoji, lane: lane),
            ),
        ],
      ),
    ],
  );
}

@widgetbook.UseCase(name: 'Default', type: RefractionReactionBurst)
Widget reactionBurstUseCase(BuildContext context) => SizedBox(
  height: 160,
  child: ColoredBox(
    color: context.refractionTheme.colors.muted,
    child: const Stack(
      fit: StackFit.expand,
      children: [
        RefractionReactionBurst(emoji: '👋', lane: 1),
        RefractionReactionBurst(emoji: '❤️', lane: 3),
      ],
    ),
  ),
);

@widgetbook.UseCase(name: 'Default Burst', type: RefractionFloatingReactions)
Widget floatingReactionsDefaultUseCase(BuildContext context) {
  return const Stack(
    children: [
      Positioned.fill(child: ColoredBox(color: Colors.black12)),
      RefractionFloatingReactions(
        reactions: [
          RefractionFloatingReaction(id: '1', emoji: '👋', lane: 0),
          RefractionFloatingReaction(id: '2', emoji: '❤️', lane: 2),
          RefractionFloatingReaction(id: '3', emoji: '🔥', lane: 4),
        ],
      ),
    ],
  );
}
