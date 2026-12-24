import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Categories', type: RefractionColorChip)
Widget defaultColorChip(BuildContext context) => SizedBox(
  width: 340,
  child: Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (var i = 1; i <= RefractionCategoryColors.count; i++)
        RefractionColorChip(label: 'Speaker $i', dot: i),
    ],
  ),
);

@widgetbook.UseCase(name: 'Editable', type: RefractionColorChip)
Widget editableColorChip(BuildContext context) => RefractionColorChip(
  label: 'Ada Lovelace',
  hint: 'Host',
  editTooltip: 'Change the name',
  onEdit: () {},
);
