import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _items = [
  RefractionAdaptiveTabItem(
    value: 'chat',
    label: 'Chat',
    icon: Icon(Icons.chat_bubble_outline),
  ),
  RefractionAdaptiveTabItem(
    value: 'calls',
    label: 'Calls',
    icon: Icon(Icons.videocam_outlined),
  ),
  RefractionAdaptiveTabItem(
    value: 'files',
    label: 'Files',
    icon: Icon(Icons.folder_outlined),
  ),
];

Widget _nav({required bool docked}) {
  var active = 'chat';
  return StatefulBuilder(
    builder: (context, setState) => RefractionAdaptiveTabNav(
      items: _items,
      active: active,
      docked: docked,
      semanticLabel: 'Main',
      onSelected: (value) => setState(() => active = value),
    ),
  );
}

@widgetbook.UseCase(name: 'In a wide window', type: RefractionAdaptiveTabNav)
Widget wideAdaptiveTabNav(BuildContext context) => _nav(docked: false);

@widgetbook.UseCase(name: 'In a narrow window', type: RefractionAdaptiveTabNav)
Widget dockedAdaptiveTabNav(BuildContext context) =>
    SizedBox(width: 360, child: _nav(docked: true));
