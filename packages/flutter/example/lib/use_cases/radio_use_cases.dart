import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionRadio)
Widget defaultRadio(BuildContext context) {
  // Radios with words of your own: the set gives them one Tab stop and arrows.
  var chosen = 1;
  return StatefulBuilder(
    builder: (context, setState) => RefractionRadioSet(
      semanticLabel: 'Seat',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          for (final (value, label) in const [(1, 'Window'), (2, 'Aisle')])
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                RefractionRadio<int>(
                  value: value,
                  groupValue: chosen,
                  onChanged: (next) => setState(() => chosen = next ?? chosen),
                  semanticLabel: label,
                ),
                ExcludeSemantics(child: Text(label)),
              ],
            ),
        ],
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Disabled', type: RefractionRadio)
Widget disabledRadio(BuildContext context) {
  return const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RefractionRadio<int>(
            value: 1,
            groupValue: 2,
            onChanged: null,
            disabled: true,
          ),
          SizedBox(width: 8),
          Text('Disabled Unselected'),
        ],
      ),
      SizedBox(height: 16),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RefractionRadio<int>(
            value: 1,
            groupValue: 1,
            onChanged: null,
            disabled: true,
          ),
          SizedBox(width: 8),
          Text('Disabled Selected'),
        ],
      ),
    ],
  );
}

const _access = [
  RefractionRadioItem(
    value: 'you',
    label: 'Only you',
    description: 'Nobody else can see that it exists.',
  ),
  RefractionRadioItem(
    value: 'team',
    label: 'Your team',
    description: 'The 12 people in Design can edit it.',
  ),
  RefractionRadioItem(
    value: 'link',
    label: 'Anyone with the link',
    description: 'Turned off by your company.',
    disabled: true,
  ),
];

@widgetbook.UseCase(name: 'With descriptions', type: RefractionRadioGroup)
Widget describedRadioGroup(BuildContext context) {
  return const RefractionRadioGroup<String>(
    initialValue: 'team',
    semanticLabel: 'Who can open this folder',
    items: _access,
  );
}

@widgetbook.UseCase(name: 'Side by side', type: RefractionRadioGroup)
Widget horizontalRadioGroup(BuildContext context) {
  return const RefractionRadioGroup<String>(
    initialValue: 'medium',
    semanticLabel: 'Priority',
    orientation: Axis.horizontal,
    items: [
      RefractionRadioItem(value: 'low', label: 'Low'),
      RefractionRadioItem(value: 'medium', label: 'Medium'),
      RefractionRadioItem(value: 'high', label: 'High'),
    ],
  );
}

@widgetbook.UseCase(
  name: 'In a field, with an error',
  type: RefractionRadioGroup,
)
Widget invalidRadioGroup(BuildContext context) {
  String? delivery;
  return StatefulBuilder(
    builder: (context, setState) => RefractionField(
      label: 'Delivery',
      required: true,
      error: delivery == null ? 'Choose how it should reach you.' : null,
      child: RefractionRadioGroup<String>(
        groupValue: delivery,
        onChanged: (next) => setState(() => delivery = next),
        items: const [
          RefractionRadioItem(
            value: 'standard',
            label: 'Standard, 5 to 7 working days',
          ),
          RefractionRadioItem(
            value: 'express',
            label: 'Express, 2 to 3 working days',
          ),
        ],
      ),
    ),
  );
}
