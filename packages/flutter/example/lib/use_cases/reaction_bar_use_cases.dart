import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _reactions = [
  RefractionReaction(
    id: 'agree',
    icon: Text('👍'),
    label: 'Agree',
    count: 5,
    userReacted: true,
    reactors: ['You', 'Dev'],
  ),
  RefractionReaction(
    id: 'looking',
    icon: Text('👀'),
    label: 'Looking',
    count: 2,
    reactors: ['Ana', 'Sam'],
  ),
  RefractionReaction(
    id: 'celebrate',
    icon: Text('🎉'),
    label: 'Celebrate',
    count: 1,
    reactors: ['Kim'],
  ),
  RefractionReaction(
    id: 'ship',
    icon: Text('🚀'),
    label: 'Ship it',
    count: 128,
  ),
  RefractionReaction(id: 'done', icon: Icon(Icons.check), label: 'Done'),
];

/// Every part and state: the reader's own and others', the rest behind a
/// button, no counts, shown only, and a narrow place.
@widgetbook.UseCase(name: 'Everything', type: RefractionReactionBar)
Widget reactionBarEverything(BuildContext context) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: [
      RefractionReactionBar(
        reactions: _reactions,
        onToggle: (_) {},
        onAddReaction: (_) {},
      ),
      RefractionReactionBar(
        reactions: _reactions,
        maxVisible: 3,
        onToggle: (_) {},
        onAddReaction: (_) {},
      ),
      RefractionReactionBar(
        reactions: _reactions,
        showCounts: false,
        onToggle: (_) {},
      ),
      const RefractionReactionBar(reactions: _reactions),
      SizedBox(
        width: 176,
        child: RefractionReactionBar(
          reactions: _reactions,
          onToggle: (_) {},
          onAddReaction: (_) {},
        ),
      ),
    ],
  ),
);

/// Another product's look, made with a style alone.
@widgetbook.UseCase(name: 'Branded', type: RefractionReactionBar)
Widget reactionBarBranded(BuildContext context) {
  final colors = RefractionTheme.of(context).data.colors;
  return Center(
    child: RefractionReactionBar(
      reactions: _reactions,
      maxVisible: 3,
      onToggle: (_) {},
      onAddReaction: (_) {},
      style: RefractionReactionBarStyle(
        gap: 8,
        height: 36,
        padding: 12,
        iconSize: 18,
        borderRadius: BorderRadius.circular(12),
        background: colors.muted,
        borderColor: Colors.transparent,
        activeBackground: colors.foreground,
        activeForeground: colors.background,
        activeBorderColor: Colors.transparent,
        countStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
