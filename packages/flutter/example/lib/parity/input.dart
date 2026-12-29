import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

Widget _column(List<Widget> inputs) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(spacing: 16, children: inputs),
);

/// An input that holds [text] at first and has the name [label] for a screen reader.
class _Input extends StatefulWidget {
  const _Input(this.label, this.input, {this.text = ''});

  final String label;
  final String text;
  final Widget Function(TextEditingController controller) input;

  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Semantics(label: widget.label, child: widget.input(_controller));
}

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    _Input(
      'Empty',
      (c) => RefractionInput(controller: c, placeholder: 'Your name'),
    ),
    _Input(
      'Filled',
      text: 'Ada Lovelace',
      (c) => RefractionInput(controller: c),
    ),
    _Input(
      'Long',
      text:
          'A value that is much longer than the room there is for it in this field',
      (c) => RefractionInput(controller: c),
    ),
    _Input(
      'Valid',
      text: 'ada@example.com',
      (c) => RefractionInput(
        controller: c,
        validationState: RefractionInputValidationState.valid,
      ),
    ),
    _Input(
      'Invalid',
      text: 'ada@',
      (c) => RefractionInput(
        controller: c,
        validationState: RefractionInputValidationState.invalid,
      ),
    ),
    _Input(
      'Read-only',
      text: 'Read-only value',
      (c) => RefractionInput(controller: c, readOnly: true),
    ),
    _Input(
      'Disabled',
      text: 'Disabled value',
      (c) => RefractionInput(controller: c, disabled: true),
    ),
    _Input(
      'Password',
      text: 'correct horse',
      (c) => RefractionInput(controller: c, obscureText: true),
    ),
  ]),
  'sizes': (_) => _column([
    for (final (size, label) in const [
      (RefractionInputSize.sm, 'Small'),
      (RefractionInputSize.defaultSize, 'Default'),
      (RefractionInputSize.lg, 'Large'),
    ])
      _Input(
        label,
        text: label,
        (c) => RefractionInput(controller: c, size: size),
      ),
  ]),
  'icons': (_) => _column([
    _Input(
      'Leading',
      (c) => RefractionInput(
        controller: c,
        leadingIcon: const MailIcon(),
        placeholder: 'you@example.com',
      ),
    ),
    _Input(
      'Trailing',
      text: 'ada@example.com',
      (c) => RefractionInput(controller: c, trailingIcon: const MailIcon()),
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      _Input(
        'Mirrored empty',
        (c) => RefractionInput(controller: c, placeholder: 'Your name'),
      ),
      _Input(
        'Mirrored valid',
        text: 'ada@example.com',
        (c) => RefractionInput(
          controller: c,
          validationState: RefractionInputValidationState.valid,
        ),
      ),
      _Input(
        'Mirrored leading',
        text: 'Ada Lovelace',
        (c) => RefractionInput(controller: c, leadingIcon: const MailIcon()),
      ),
      _Input(
        'Mirrored long',
        text:
            'A value that is much longer than the room there is for it in this field',
        (c) => RefractionInput(controller: c),
      ),
    ]),
  ),
};
