import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

typedef _Row = (String title, String? description);

const List<_Row> _three = [
  ('Account', 'Sign in or create an account.'),
  ('Shipping', 'Where the order goes.'),
  ('Payment', 'Look it over and pay.'),
];

const List<_Row> _four = [
  ('Account', null),
  ('Shipping', null),
  ('Payment', null),
  ('Review', null),
];

const List<_Row> _long = [
  (
    'Tell us who is going to receive the parcel and where it should be taken',
    'A name, a street, a town and the number to ring when nobody answers the door. All of it can be changed until the parcel leaves.',
  ),
  ('Pay', 'By card.'),
];

class _Flow extends StatefulWidget {
  const _Flow(
    this.rows, {
    this.start = 1,
    this.orientation = Axis.vertical,
    this.press = false,
    this.icons,
  });

  final List<_Row> rows;
  final int start;
  final Axis orientation;
  final bool press;
  final List<Widget>? icons;

  @override
  State<_Flow> createState() => _FlowState();
}

class _FlowState extends State<_Flow> {
  late int _current = widget.start;

  @override
  Widget build(BuildContext context) => RefractionSteps(
    currentStep: _current,
    orientation: widget.orientation,
    onStepTap: widget.press
        ? (index) => setState(() => _current = index)
        : null,
    steps: [
      for (final (index, (title, description)) in widget.rows.indexed)
        RefractionStepItem(
          title: Text(title),
          description: description == null ? null : Text(description),
          indicator: widget.icons?[index],
        ),
    ],
  );
}

final Map<String, WidgetBuilder> examples = {
  'vertical': (_) => const _Flow(_three),
  'horizontal': (_) => const _Flow(_four, orientation: Axis.horizontal),
  'pressable': (_) =>
      const _Flow(_three, start: 2, orientation: Axis.horizontal, press: true),
  'pressable-vertical': (_) => const _Flow(_three, press: true),
  'icons': (_) =>
      const _Flow(_three, icons: [MailIcon(), PlusIcon(), MailIcon()]),
  'long': (_) => const _Flow(_long, start: 0),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: _Flow(_three),
  ),
};
