import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class _Field extends StatefulWidget {
  const _Field({
    required this.hint,
    this.initial = '',
    this.disabled = false,
    this.invalid = false,
  });

  final String hint;
  final String initial;
  final bool disabled;
  final bool invalid;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefractionCommandInput(
    controller: _text,
    placeholder: widget.hint,
    semanticLabel: widget.hint,
    disabled: widget.disabled,
    invalid: widget.invalid,
  );
}

class _Mention extends StatefulWidget {
  const _Mention({required this.hint});

  final String hint;

  @override
  State<_Mention> createState() => _MentionState();
}

class _MentionState extends State<_Mention> {
  String _last = 'Nothing yet';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RefractionCommandInput(
        placeholder: widget.hint,
        semanticLabel: widget.hint,
        triggers: const [CommandTrigger(char: '@')],
        popoverWidth: 224,
        onCommandCommit: (trigger, search) =>
            setState(() => _last = 'Chosen $trigger$search'),
        onCommandCancel: () => setState(() => _last = 'Given up'),
        popoverBuilder: (context, trigger, search, close) {
          final data = RefractionTheme.of(context).data;
          return Container(
            width: 224,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: data.colors.popover,
              border: Border.all(color: data.colors.border),
              borderRadius: BorderRadius.circular(data.borderRadius - 2),
              boxShadow: data.dropdownShadow,
            ),
            child: Text(
              'People for $trigger$search',
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                color: data.colors.popoverForeground,
              ),
            ),
          );
        },
      ),
      const SizedBox(height: 64),
      Text(_last),
    ],
  );
}

Widget _column(List<Widget> children) => SizedBox(
  width: 320,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

const _long =
    'Could you look at the notes again before Friday, and tell Grace Hopper which of the tables still need a second pass?';

final Map<String, WidgetBuilder> examples = {
  'empty': (context) => _column(const [_Field(hint: 'Write a comment')]),
  'filled': (context) =>
      _column(const [_Field(hint: 'Write a comment', initial: _long)]),
  'disabled': (context) => _column(const [
    _Field(hint: 'Comment is closed', disabled: true),
    _Field(hint: 'Reply', initial: 'Ship it', disabled: true),
  ]),
  'invalid': (context) => _column(const [
    _Field(hint: 'Write a comment', initial: 'Too short', invalid: true),
  ]),
  'mention': (context) =>
      const SizedBox(width: 320, child: _Mention(hint: 'Write a comment')),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(width: 320, child: _Mention(hint: 'اكتب تعليقا')),
  ),
};
