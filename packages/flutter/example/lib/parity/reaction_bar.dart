import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

RefractionReaction _reaction(
  String emoji,
  int count, {
  bool mine = false,
  String? label,
  List<String> reactors = const [],
}) => RefractionReaction(
  id: emoji,
  icon: Text(emoji),
  count: count,
  userReacted: mine,
  label: label,
  reactors: reactors,
);

final _reactions = [
  _reaction('👍', 3, mine: true),
  _reaction('🎉', 1),
  _reaction('❤️', 12),
];
final _named = [
  _reaction(
    '👍',
    3,
    mine: true,
    label: 'Thumbs up',
    reactors: ['You', 'Ada Lovelace', 'Grace Hopper'],
  ),
  _reaction(
    '🎉',
    8,
    label: 'Party',
    reactors: [
      'Alan Turing',
      'Barbara Liskov',
      'Edsger Dijkstra',
      'Donald Knuth',
      'Ada Lovelace',
      'Grace Hopper',
      'John Backus',
      'Niklaus Wirth',
    ],
  ),
];
final _many = [
  for (final (i, emoji) in ['👍', '🎉', '❤️', '😂', '🔥', '👀'].indexed)
    _reaction(emoji, i + 1, mine: i == 1),
];
final _big = [_reaction('👍', 1204), _reaction('🔥', 99999, mine: true)];

void _toggle(String id) {}
void _add(BuildContext context) {}

final Map<String, WidgetBuilder> examples = {
  'reactions': (_) => RefractionReactionBar(
    reactions: _reactions,
    onToggle: _toggle,
    onAddReaction: _add,
  ),
  'named': (_) => Padding(
    padding: const EdgeInsets.only(top: 80),
    child: RefractionReactionBar(reactions: _named, onToggle: _toggle),
  ),
  'overflow': (_) => RefractionReactionBar(
    reactions: _many,
    maxVisible: 3,
    onToggle: _toggle,
    onAddReaction: _add,
  ),
  'no-counts': (_) => RefractionReactionBar(
    reactions: _reactions,
    showCounts: false,
    onToggle: _toggle,
  ),
  'empty': (_) => RefractionReactionBar(
    reactions: const [],
    onToggle: _toggle,
    onAddReaction: _add,
  ),
  'wrap': (_) => SizedBox(
    width: 200,
    child: RefractionReactionBar(
      reactions: [..._many, ..._big],
      onToggle: _toggle,
      onAddReaction: _add,
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RefractionReactionBar(
          reactions: _reactions,
          onToggle: _toggle,
          onAddReaction: _add,
        ),
      ),
    ),
  ),
};
