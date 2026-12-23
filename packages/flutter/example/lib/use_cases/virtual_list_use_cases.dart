import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _row(BuildContext context, int item, int index) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  child: Text(
    'Message ${item + 1}',
    style: context.refractionTheme.textStyle.copyWith(fontSize: 14),
  ),
);

@widgetbook.UseCase(name: 'Ten thousand rows', type: RefractionVirtualList)
Widget defaultVirtualList(BuildContext context) => SizedBox(
  width: 280,
  height: 200,
  child: RefractionVirtualList<int>(
    semanticLabel: 'Messages',
    items: List.generate(10000, (i) => i),
    itemKey: (i) => i,
    itemBuilder: _row,
  ),
);

@widgetbook.UseCase(name: 'History', type: RefractionVirtualList)
Widget historyVirtualList(BuildContext context) => SizedBox(
  width: 280,
  height: 200,
  child: RefractionVirtualList<int>(
    semanticLabel: 'History',
    anchor: RefractionVirtualListAnchor.end,
    items: const [0, 1, 2],
    itemKey: (i) => i,
    itemBuilder: _row,
  ),
);
