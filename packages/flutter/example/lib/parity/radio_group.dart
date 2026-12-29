import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(Widget child) => SizedBox(width: 320, child: child);

List<RefractionRadioItem<String>> _plain(List<String> names) => [
  for (final name in names) RefractionRadioItem(value: name, label: name),
];

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column(
    const RefractionRadioGroup<String>(
      semanticLabel: 'Plan',
      initialValue: 'monthly',
      items: [
        RefractionRadioItem(
          value: 'monthly',
          label: 'Monthly',
          description: 'Cancel at any time.',
        ),
        RefractionRadioItem(
          value: 'yearly',
          label: 'Yearly',
          description: 'Two months free.',
        ),
        RefractionRadioItem(value: 'once', label: 'Once'),
      ],
    ),
  ),
  'horizontal': (_) => _column(
    RefractionRadioGroup<String>(
      semanticLabel: 'Size',
      orientation: Axis.horizontal,
      initialValue: 'Small',
      items: _plain(['Small', 'Medium', 'Large', 'Extra large', 'Huge']),
    ),
  ),
  'disabled': (_) => _column(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 32,
      children: const [
        RefractionRadioGroup<String>(
          semanticLabel: 'Channel',
          initialValue: 'Post',
          disabled: true,
          items: [
            RefractionRadioItem(value: 'Email', label: 'Email'),
            RefractionRadioItem(
              value: 'Post',
              label: 'Post',
              description: 'Takes a week.',
            ),
          ],
        ),
        RefractionRadioGroup<String>(
          semanticLabel: 'Seat',
          initialValue: 'Aisle',
          items: [
            RefractionRadioItem(value: 'Aisle', label: 'Aisle'),
            RefractionRadioItem(
              value: 'Window',
              label: 'Window',
              disabled: true,
              description: 'All taken.',
            ),
          ],
        ),
      ],
    ),
  ),
  'invalid': (_) => _column(const _Reach()),
  'long': (_) => _column(
    const RefractionRadioGroup<String>(
      semanticLabel: 'Long',
      initialValue: 'a',
      items: [
        RefractionRadioItem(
          value: 'a',
          label:
              'A label that is much longer than the room there is for it in one line of this column',
          description:
              'And a description that also runs on over more than one line of this column.',
        ),
        RefractionRadioItem(value: 'b', label: 'Short'),
      ],
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(
      RefractionRadioGroup<String>(
        semanticLabel: 'תוכנית',
        orientation: Axis.horizontal,
        initialValue: 'חודשי',
        items: _plain(['חודשי', 'שנתי', 'פעם אחת']),
      ),
    ),
  ),
};

/// A group in a field that has an error until something is chosen.
class _Reach extends StatefulWidget {
  const _Reach();

  @override
  State<_Reach> createState() => _ReachState();
}

class _ReachState extends State<_Reach> {
  String? _value;

  @override
  Widget build(BuildContext context) => RefractionField(
    label: 'How shall we reach you?',
    error: 'Choose one.',
    child: RefractionRadioGroup<String>(
      groupValue: _value,
      onChanged: (value) => setState(() => _value = value),
      items: _plain(['Letter', 'Telephone']),
    ),
  );
}
