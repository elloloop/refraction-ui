import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionJumpToLatest)
Widget defaultJumpToLatest(BuildContext context) => const _Conversation();

@widgetbook.UseCase(name: 'To the first new one', type: RefractionJumpToLatest)
Widget firstNewJumpToLatest(BuildContext context) =>
    const _Conversation(jumpTo: RefractionJumpTarget.firstUnread);

@widgetbook.UseCase(name: 'Branded', type: RefractionJumpToLatest)
Widget brandedJumpToLatest(BuildContext context) {
  final colors = context.refractionColors;
  return _Conversation(
    style: RefractionJumpToLatestStyle(
      background: colors.popover,
      hoverBackground: colors.muted,
      foreground: colors.popoverForeground,
      borderColor: colors.border,
      borderRadius: BorderRadius.circular(8),
      height: 40,
      gap: 10,
      duration: const Duration(milliseconds: 400),
    ),
  );
}

/// A conversation that is scrolled up while messages come in.
class _Conversation extends StatefulWidget {
  const _Conversation({this.jumpTo = RefractionJumpTarget.latest, this.style});

  final RefractionJumpTarget jumpTo;
  final RefractionJumpToLatestStyle? style;

  static const _row = 36.0;

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final _scroll = ScrollController();
  late final _latest = RefractionJumpToLatestController(
    scrollController: _scroll,
    keys: _keys,
    scrollToItem: (_, index, {required animate}) {
      final place = math.min(
        index * _Conversation._row,
        _scroll.position.maxScrollExtent,
      );
      if (!animate) return _scroll.jumpTo(place);
      _scroll.animateTo(
        place,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    },
  );
  final _keys = [for (var i = 1; i <= 20; i++) i];

  void _add() {
    setState(() => _keys.add(_keys.length + 1));
    _latest.updateKeys(_keys);
  }

  @override
  void dispose() {
    _latest.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 360,
    height: 260,
    child: Column(
      spacing: 8,
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              ListView.builder(
                controller: _scroll,
                itemExtent: _Conversation._row,
                itemCount: _keys.length,
                itemBuilder: (context, i) => Text(
                  'Message ${_keys[i]}',
                  style: context.refractionTheme.textStyle.copyWith(
                    color: context.refractionColors.foreground,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RefractionJumpToLatest(
                  controller: _latest,
                  jumpTo: widget.jumpTo,
                  style: widget.style,
                ),
              ),
            ],
          ),
        ),
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          onPressed: _add,
          child: const Text('Send a message'),
        ),
      ],
    ),
  );
}
