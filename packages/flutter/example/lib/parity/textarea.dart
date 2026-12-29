import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(spacing: 16, children: children),
);

/// A text area that holds [text] at first and has the name [label] for a screen
/// reader.
class _Area extends StatefulWidget {
  const _Area(this.label, this.area, {this.text = ''});

  final String label;
  final String text;
  final Widget Function(TextEditingController controller, String name) area;

  @override
  State<_Area> createState() => _AreaState();
}

class _AreaState extends State<_Area> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.area(_controller, widget.label);
}

const _long =
    'A note that is much longer than one line of this field, so that it wraps onto the lines below, and then goes on for a while longer so that the field has to grow with it.';

_Area _empty() => _Area(
  'Empty',
  (c, name) => RefractionTextarea(
    controller: c,
    semanticLabel: name,
    placeholder: 'Write your message',
  ),
);

_Area _longArea() => _Area(
  'Long',
  text: _long,
  (c, name) => RefractionTextarea(controller: c, semanticLabel: name),
);

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    _empty(),
    _Area(
      'Filled',
      text: 'Dear Grace,\nThe notes are ready.',
      (c, name) => RefractionTextarea(controller: c, semanticLabel: name),
    ),
    _longArea(),
    _Area(
      'Invalid',
      text: 'Too short',
      (c, name) =>
          RefractionTextarea(controller: c, semanticLabel: name, invalid: true),
    ),
    _Area(
      'Read-only',
      text: 'Read-only value',
      (c, name) => RefractionTextarea(
        controller: c,
        semanticLabel: name,
        readOnly: true,
      ),
    ),
    _Area(
      'Disabled',
      text: 'Disabled value',
      (c, name) => RefractionTextarea(
        controller: c,
        semanticLabel: name,
        disabled: true,
      ),
    ),
  ]),
  'sizes': (_) => _column([
    for (final (size, label) in const [
      (RefractionInputSize.sm, 'Small'),
      (RefractionInputSize.defaultSize, 'Default'),
      (RefractionInputSize.lg, 'Large'),
    ])
      _Area(
        label,
        text: label,
        (c, name) =>
            RefractionTextarea(controller: c, semanticLabel: name, size: size),
      ),
  ]),
  'rows': (_) => _column([
    _Area(
      'Four rows',
      (c, name) => RefractionTextarea(
        controller: c,
        semanticLabel: name,
        minLines: 4,
        placeholder: 'Four rows at least',
      ),
    ),
    _Area(
      'Grows',
      (c, name) => RefractionTextarea(
        controller: c,
        semanticLabel: name,
        maxLines: 4,
        placeholder: 'Grows to four rows',
      ),
    ),
    _Area(
      'Capped',
      text: 'one\ntwo\nthree\nfour\nfive',
      (c, name) =>
          RefractionTextarea(controller: c, semanticLabel: name, maxLines: 3),
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([_empty(), _longArea()]),
  ),
};
