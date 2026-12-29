import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(spacing: 16, children: children),
);

/// A password field that holds [text] at first and has the name [label] for a
/// screen reader.
class _Password extends StatefulWidget {
  const _Password(this.label, this.field, {this.text = ''});

  final String label;
  final String text;
  final Widget Function(TextEditingController controller, String name) field;

  @override
  State<_Password> createState() => _PasswordState();
}

class _PasswordState extends State<_Password> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.field(_controller, widget.label);
}

_Password _secret() => _Password(
  'Secret',
  text: 'correct horse',
  (c, name) => RefractionPasswordInput(controller: c, semanticLabel: name),
);

_Password _empty() => _Password(
  'Empty',
  (c, name) => RefractionPasswordInput(
    controller: c,
    semanticLabel: name,
    placeholder: 'Password',
  ),
);

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    _empty(),
    _Password(
      'Filled',
      text: 'correct horse',
      (c, name) => RefractionPasswordInput(controller: c, semanticLabel: name),
    ),
    _Password(
      'Long',
      text:
          'a very long passphrase that is wider than the room there is for it here',
      (c, name) => RefractionPasswordInput(controller: c, semanticLabel: name),
    ),
    _Password(
      'Valid',
      text: 'correct horse',
      (c, name) => RefractionPasswordInput(
        controller: c,
        semanticLabel: name,
        validationState: RefractionInputValidationState.valid,
      ),
    ),
    _Password(
      'Invalid',
      text: 'abc',
      (c, name) => RefractionPasswordInput(
        controller: c,
        semanticLabel: name,
        validationState: RefractionInputValidationState.invalid,
      ),
    ),
    _Password(
      'Read-only',
      text: 'correct horse',
      (c, name) => RefractionPasswordInput(
        controller: c,
        semanticLabel: name,
        readOnly: true,
      ),
    ),
    _Password(
      'Disabled',
      text: 'correct horse',
      (c, name) => RefractionPasswordInput(
        controller: c,
        semanticLabel: name,
        disabled: true,
      ),
    ),
    _Password(
      'Leading',
      (c, name) => RefractionPasswordInput(
        controller: c,
        semanticLabel: name,
        leadingIcon: const MailIcon(),
        placeholder: 'With an icon',
      ),
    ),
  ]),
  'one': (_) => _column([_secret()]),
  'sizes': (_) => _column([
    for (final (size, label) in const [
      (RefractionInputSize.sm, 'Small'),
      (RefractionInputSize.defaultSize, 'Default'),
      (RefractionInputSize.lg, 'Large'),
    ])
      _Password(
        label,
        text: label,
        (c, name) => RefractionPasswordInput(
          controller: c,
          semanticLabel: name,
          size: size,
        ),
      ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([_secret(), _empty()]),
  ),
};
