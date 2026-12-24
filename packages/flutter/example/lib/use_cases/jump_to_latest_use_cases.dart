import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionJumpToLatest)
Widget defaultJumpToLatest(BuildContext context) => const _Conversation();

/// A conversation that is scrolled up while messages come in.
class _Conversation extends StatefulWidget {
  const _Conversation();

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final _scroll = ScrollController();
  late final _latest = RefractionJumpToLatestController(
    scrollController: _scroll,
    keys: _keys,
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
                itemExtent: 36,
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
                child: RefractionJumpToLatest(controller: _latest),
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
