import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

List<Widget> _items({required bool collapsed}) => [
  RefractionNavItem(
    label: 'Chats',
    icon: const Icon(Icons.chat_bubble_outline),
    activeIcon: const Icon(Icons.chat_bubble),
    count: 2,
    selected: true,
    collapsed: collapsed,
    onTap: () {},
  ),
  RefractionNavItem(
    label: 'Mail',
    icon: const Icon(Icons.mail_outline),
    count: 128,
    collapsed: collapsed,
    onTap: () {},
  ),
  RefractionNavItem(
    label: 'Calls',
    icon: const Icon(Icons.call_outlined),
    semanticLabel: 'Calls, a call is live',
    liveDot: const RefractionLiveDot(),
    collapsed: collapsed,
    onTap: () {},
  ),
  RefractionNavItem(
    label: 'Settings',
    icon: const Icon(Icons.settings_outlined),
    collapsed: collapsed,
    onTap: () {},
  ),
];

@widgetbook.UseCase(name: 'Sidebar', type: RefractionNavItem)
Widget defaultNavItem(BuildContext context) => SizedBox(
  width: 220,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: _items(collapsed: false),
  ),
);

@widgetbook.UseCase(name: 'Rail', type: RefractionNavItem)
Widget collapsedNavItem(BuildContext context) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 4,
  children: _items(collapsed: true),
);
