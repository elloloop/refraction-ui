import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// A checkbox that keeps its own value. A null [initial] is the mixed state.
class _Box extends StatefulWidget {
  const _Box({
    this.label,
    this.initial = false,
    this.mixed = false,
    this.invalid = false,
    this.disabled = false,
    this.size = RefractionCheckboxSize.defaultSize,
  });

  final String? label;
  final bool initial;
  final bool mixed;
  final bool invalid;
  final bool disabled;
  final RefractionCheckboxSize size;

  @override
  State<_Box> createState() => _BoxState();
}

class _BoxState extends State<_Box> {
  late bool _value = widget.initial;
  late bool _mixed = widget.mixed;

  @override
  Widget build(BuildContext context) {
    final box = RefractionCheckbox(
      value: _value,
      indeterminate: _mixed,
      invalid: widget.invalid,
      disabled: widget.disabled,
      size: widget.size,
      onChanged: (value) => setState(() {
        _value = value ?? false;
        _mixed = false;
      }),
    );
    final label = widget.label;
    return label == null ? box : Semantics(label: label, child: box);
  }
}

Widget _column(List<Widget> children) => SizedBox(
  width: 320,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: children,
  ),
);

Widget _field(String label, _Box box, {String? hint, String? error}) =>
    RefractionField(
      label: label,
      hint: hint,
      error: error,
      layout: RefractionFieldLayout.inline,
      child: box,
    );

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column(const [
    _Box(label: 'Unchecked'),
    _Box(label: 'Checked', initial: true),
    _Box(label: 'Mixed', mixed: true),
    _Box(label: 'Invalid', invalid: true),
    _Box(label: 'Disabled', disabled: true),
    _Box(label: 'Disabled checked', disabled: true, initial: true),
    _Box(label: 'Disabled mixed', disabled: true, mixed: true),
  ]),
  'sizes': (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      for (final (size, name) in const [
        (RefractionCheckboxSize.sm, 'sm'),
        (RefractionCheckboxSize.defaultSize, 'default'),
        (RefractionCheckboxSize.lg, 'lg'),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            _Box(size: size, label: '$name unchecked'),
            _Box(size: size, label: '$name checked', initial: true),
            _Box(size: size, label: '$name mixed', mixed: true),
          ],
        ),
    ],
  ),
  'labelled': (_) => _column([
    _field('Send me news', const _Box()),
    _field(
      'Keep me signed in',
      const _Box(initial: true),
      hint: 'Only on a device of your own.',
    ),
    _field(
      'I agree to the terms',
      const _Box(),
      error: 'Agree to the terms to go on.',
    ),
    _field(
      'A label that is much longer than the room there is for it in one line of this column',
      const _Box(),
    ),
    _field('Not for you', const _Box(disabled: true)),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      _field('שלחו לי חדשות', const _Box()),
      _field(
        'השאירו אותי מחובר',
        const _Box(initial: true),
        hint: 'רק במכשיר שלכם.',
      ),
    ]),
  ),
};
