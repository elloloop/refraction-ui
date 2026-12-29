import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// A switch that keeps its own value.
class _Turn extends StatefulWidget {
  const _Turn({
    this.label,
    this.initial = false,
    this.disabled = false,
    this.size = RefractionSwitchSize.defaultSize,
  });

  final String? label;
  final bool initial;
  final bool disabled;
  final RefractionSwitchSize size;

  @override
  State<_Turn> createState() => _TurnState();
}

class _TurnState extends State<_Turn> {
  late bool _on = widget.initial;

  @override
  Widget build(BuildContext context) {
    final turn = RefractionSwitch(
      value: _on,
      disabled: widget.disabled,
      size: widget.size,
      onChanged: (value) => setState(() => _on = value),
    );
    final label = widget.label;
    return label == null ? turn : Semantics(label: label, child: turn);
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

Widget _field(String label, _Turn turn, {String? hint}) => RefractionField(
  label: label,
  hint: hint,
  layout: RefractionFieldLayout.inline,
  child: turn,
);

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column(const [
    _Turn(label: 'Off'),
    _Turn(label: 'On', initial: true),
    _Turn(label: 'Disabled off', disabled: true),
    _Turn(label: 'Disabled on', disabled: true, initial: true),
  ]),
  'sizes': (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      for (final (size, name) in const [
        (RefractionSwitchSize.sm, 'sm'),
        (RefractionSwitchSize.defaultSize, 'default'),
        (RefractionSwitchSize.lg, 'lg'),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            _Turn(size: size, label: '$name off'),
            _Turn(size: size, label: '$name on', initial: true),
          ],
        ),
    ],
  ),
  'labelled': (_) => _column([
    _field('Flight mode', const _Turn()),
    _field(
      'Sounds',
      const _Turn(initial: true),
      hint: 'Plays a tone for a new message.',
    ),
    _field(
      'A label that is much longer than the room there is for it in one line of this column',
      const _Turn(),
    ),
    _field('Not for you', const _Turn(disabled: true)),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      _field('מצב טיסה', const _Turn()),
      _field('צלילים', const _Turn(initial: true)),
    ]),
  ),
};
