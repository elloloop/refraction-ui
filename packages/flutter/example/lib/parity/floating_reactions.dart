import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _emoji = ['👍', '🎉', '❤️', '😂', '🔥'];

Widget _stage(List<Widget> children) => Builder(
  builder: (context) => Container(
    width: 300,
    height: 240,
    decoration: BoxDecoration(
      border: Border.all(color: context.refractionTheme.colors.border),
    ),
    child: Stack(fit: StackFit.expand, children: children),
  ),
);

class _Live extends StatefulWidget {
  const _Live();

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  final _reactions = RefractionFloatingReactionsController();

  @override
  void dispose() {
    _reactions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      RefractionButton(
        onPressed: () => _reactions.emit('🎉', id: 'a', lane: 2),
        child: const Text('React'),
      ),
      _stage([
        ListenableBuilder(
          listenable: _reactions,
          builder: (context, _) =>
              RefractionFloatingReactions(reactions: _reactions.reactions),
        ),
      ]),
    ],
  );
}

final Map<String, WidgetBuilder> examples = {
  'lanes': (_) => _stage([
    for (final (i, e) in _emoji.indexed)
      RefractionReactionBurst(emoji: e, lane: i, lanes: 5),
  ]),
  'clamped': (_) => _stage(const [
    RefractionReactionBurst(emoji: '👍', lane: -2, lanes: 3),
    RefractionReactionBurst(emoji: '🔥', lane: 9, lanes: 3),
  ]),
  'overlay': (_) => _stage(const [
    RefractionFloatingReactions(
      reactions: [
        RefractionFloatingReaction(id: '1', emoji: '❤️', lane: 1),
        RefractionFloatingReaction(id: '2', emoji: '🎉', lane: 3),
      ],
    ),
  ]),
  'empty': (_) => _stage(const [RefractionFloatingReactions(reactions: [])]),
  'live': (_) => const _Live(),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: _stage(const [
          RefractionReactionBurst(emoji: '👍', lane: 0, lanes: 5),
          RefractionReactionBurst(emoji: '🎉', lane: 1, lanes: 5),
        ]),
      ),
    ),
  ),
};
