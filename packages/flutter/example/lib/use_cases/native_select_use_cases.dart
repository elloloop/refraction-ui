import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Compact sizes', type: RefractionSelect)
Widget compactSelects(BuildContext context) => SizedBox(
  width: 240,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      for (final size in RefractionSelectSize.values)
        RefractionSelect<String>(
          size: size,
          value: 'ada',
          onChanged: (_) {},
          items: const [
            DropdownMenuItem(value: 'ada', child: Text('Ada Lovelace')),
            DropdownMenuItem(value: 'alan', child: Text('Alan Turing')),
          ],
        ),
    ],
  ),
);
