import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

/// Holds the text of an input or a text area.
class _Text extends StatefulWidget {
  const _Text(this.builder, {this.text = ''});

  final String text;
  final Widget Function(TextEditingController controller) builder;

  @override
  State<_Text> createState() => _TextState();
}

class _TextState extends State<_Text> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

Widget _input({String text = '', String? placeholder}) => _Text(
  text: text,
  (c) => RefractionInput(controller: c, placeholder: placeholder),
);

/// Holds whether a checkbox or a switch is on.
class _On extends StatefulWidget {
  const _On(this.builder, {this.start = false});

  final bool start;
  final Widget Function(bool value, ValueChanged<bool> change) builder;

  @override
  State<_On> createState() => _OnState();
}

class _OnState extends State<_On> {
  late bool _value = widget.start;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (value) => setState(() => _value = value));
}

Widget _check({bool start = false}) => _On(
  start: start,
  (value, change) => RefractionCheckbox(
    value: value,
    onChanged: (next) => change(next ?? false),
  ),
);

Widget _toggle({bool start = false}) => _On(
  start: start,
  (value, change) => RefractionSwitch(value: value, onChanged: change),
);

final Map<String, WidgetBuilder> examples = {
  'stacked': (_) => _column([
    RefractionField(
      label: 'Work email',
      hint: 'We only use it to sign you in.',
      required: true,
      child: _input(placeholder: 'ada@example.com'),
    ),
    RefractionField(label: 'Nickname', optional: true, child: _input()),
    RefractionField(
      label: 'Password',
      error: 'Use at least 12 characters.',
      hint: 'Not shown while there is an error.',
      child: _Text(
        text: 'abc',
        (c) => RefractionInput(controller: c, obscureText: true),
      ),
    ),
    RefractionField(
      label: 'Account',
      hint: 'This cannot be changed.',
      child: _Text(
        text: 'Ada Lovelace',
        (c) => RefractionInput(controller: c, disabled: true),
      ),
    ),
    RefractionField(
      label: 'About you',
      hint: 'A few words.',
      child: _Text(
        (c) =>
            RefractionTextarea(controller: c, placeholder: 'I write programs.'),
      ),
    ),
  ]),
  'beside': (_) => _column([
    RefractionField(
      label: 'Keep me signed in',
      layout: RefractionFieldLayout.inline,
      child: _check(),
    ),
    RefractionField(
      label: 'Send me the weekly summary',
      layout: RefractionFieldLayout.inline,
      hint: 'Every Monday morning.',
      child: _check(start: true),
    ),
    RefractionField(
      label: 'I agree to the terms',
      layout: RefractionFieldLayout.inline,
      required: true,
      error: 'Agree to the terms to go on.',
      child: _check(),
    ),
    RefractionField(
      label: 'Dark mode',
      layout: RefractionFieldLayout.inline,
      child: _toggle(start: true),
    ),
    RefractionField(
      label: 'Email notifications',
      layout: RefractionFieldLayout.horizontal,
      hint: 'Replies and mentions.',
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        heightFactor: 1,
        child: _toggle(),
      ),
    ),
    RefractionField(
      label: 'Name',
      layout: RefractionFieldLayout.horizontal,
      child: _input(text: 'Grace Hopper'),
    ),
  ]),
  'eyebrow': (_) => _column([
    RefractionField(
      label: 'Project',
      labelTone: RefractionFieldLabelTone.eyebrow,
      hint: 'Shown in the list.',
      child: _input(text: 'Analytical engine'),
    ),
    RefractionField(
      label: 'Owner',
      labelTone: RefractionFieldLabelTone.eyebrow,
      required: true,
      child: _input(text: 'Ada Lovelace'),
    ),
    RefractionField(
      label: 'Archived',
      labelTone: RefractionFieldLabelTone.eyebrow,
      layout: RefractionFieldLayout.inline,
      child: _check(),
    ),
  ]),
  'long': (_) => _column([
    RefractionField(
      label:
          'The name of the person we should write to when nobody else in the team answers',
      hint:
          'They get one message a day at most, and can turn that off at any time from any of those messages.',
      required: true,
      child: _input(),
    ),
    RefractionField(
      label: 'Billing address',
      error:
          'The address has to name a street, a town and a post code, so that the invoice can reach you by post.',
      child: _input(text: '12 Analytical Row'),
    ),
    RefractionField(
      label:
          'Tell everybody in the workspace whenever a document that I own is moved or removed',
      layout: RefractionFieldLayout.inline,
      child: _check(),
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      RefractionField(
        label: 'Work email',
        hint: 'We only use it to sign you in.',
        required: true,
        child: _input(placeholder: 'ada@example.com'),
      ),
      RefractionField(
        label: 'Keep me signed in',
        layout: RefractionFieldLayout.inline,
        hint: 'On this device.',
        child: _check(start: true),
      ),
      RefractionField(
        label: 'Email notifications',
        layout: RefractionFieldLayout.horizontal,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          heightFactor: 1,
          child: _toggle(start: true),
        ),
      ),
    ]),
  ),
};
