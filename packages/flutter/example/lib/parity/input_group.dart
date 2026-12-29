import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

/// An input that holds [text] at first and has the name [label] for a screen
/// reader.
class _Input extends StatefulWidget {
  const _Input(
    this.label, {
    this.text = '',
    this.placeholder,
    this.size = RefractionInputSize.defaultSize,
    this.validationState,
    this.readOnly = false,
    this.disabled = false,
  });

  final String label;
  final String text;
  final String? placeholder;
  final RefractionInputSize size;
  final RefractionInputValidationState? validationState;
  final bool readOnly;
  final bool disabled;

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
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: RefractionInput(
      controller: _controller,
      placeholder: widget.placeholder,
      size: widget.size,
      validationState: widget.validationState,
      readOnly: widget.readOnly,
      disabled: widget.disabled,
    ),
  );
}

const _at = RefractionInputGroupAddon(child: Text('@'));

Widget _button(String words) =>
    RefractionInputGroupButton(onPressed: () {}, child: Text(words));

Widget _website({List<Widget> after = const []}) => RefractionInputGroup(
  children: [
    const RefractionInputGroupText(child: Text('https://')),
    const _Input('Website', placeholder: 'example.com'),
    ...after,
  ],
);

const _amount = RefractionInputGroup(
  children: [
    _Input('Amount', text: '120'),
    RefractionInputGroupAddon(child: Text('USD')),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'parts': (_) => _column([
    _website(),
    _amount,
    const RefractionInputGroup(
      children: [
        RefractionInputGroupAddon(child: MailIcon()),
        _Input('Email', placeholder: 'ada@example.com'),
      ],
    ),
    RefractionInputGroup(
      children: [
        const _Input('Handle', text: 'grace'),
        _button('Check'),
      ],
    ),
    RefractionInputGroup(
      children: [
        const RefractionInputGroupText(child: Text(r'$')),
        const _Input('Price', text: '40'),
        const RefractionInputGroupText(child: Text('per month')),
        RefractionInputGroupButton(
          onPressed: () {},
          semanticLabel: 'Add',
          child: const PlusIcon(),
        ),
      ],
    ),
    const RefractionInputGroup(
      children: [
        RefractionInputGroupAddon(child: Text('A much longer label')),
        _Input(
          'Long',
          text: 'A value that is much longer than the room there is',
        ),
      ],
    ),
  ]),
  'states': (_) => _column([
    const RefractionInputGroup(
      children: [
        _at,
        _Input(
          'Invalid',
          text: 'ada lovelace',
          validationState: RefractionInputValidationState.invalid,
        ),
      ],
    ),
    const RefractionInputGroup(
      children: [
        _at,
        _Input(
          'Valid',
          text: 'ada',
          validationState: RefractionInputValidationState.valid,
        ),
      ],
    ),
    RefractionInputGroup(
      children: [
        _at,
        const _Input('Read-only', text: 'ada', readOnly: true),
        _button('Copy'),
      ],
    ),
    const RefractionInputGroup(
      children: [
        _at,
        _Input('Disabled', text: 'ada', disabled: true),
        RefractionInputGroupButton(onPressed: null, child: Text('Save')),
      ],
    ),
  ]),
  'column': (_) => _column([
    RefractionInputGroup(
      orientation: RefractionInputGroupOrientation.vertical,
      children: [
        const RefractionInputGroupAddon(child: Text('Message')),
        const _Input('Subject', placeholder: 'Subject'),
        const _Input('Body', placeholder: 'Body'),
        _button('Send'),
      ],
    ),
  ]),
  'sizes': (_) => _column([
    for (final (size, label) in const [
      (RefractionInputSize.sm, 'Small'),
      (RefractionInputSize.lg, 'Large'),
    ])
      RefractionInputGroup(
        children: [
          _at,
          _Input(label, text: label, size: size),
          _button('Go'),
        ],
      ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      _website(after: [_button('Check')]),
      _amount,
    ]),
  ),
};
