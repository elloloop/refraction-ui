import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionTabs)
Widget defaultTabs(BuildContext context) {
  return RefractionTabs(
    initialIndex: 0,
    tabs: ['Account', 'Password', 'Sessions'],
    children: [
      Text('Account Settings Content'),
      Text('Password Settings Content'),
      Text('Active Sessions Content'),
    ],
  );
}

@widgetbook.UseCase(name: 'Preselected Index', type: RefractionTabs)
Widget preselectedTabs(BuildContext context) {
  return RefractionTabs(
    initialIndex: 2,
    tabs: ['Account', 'Password', 'Sessions'],
    children: [
      Text('Account Settings Content'),
      Text('Password Settings Content'),
      Text('Active Sessions Content'),
    ],
  );
}

@widgetbook.UseCase(name: 'Icons, disabled', type: RefractionTabs)
Widget iconTabs(BuildContext context) => RefractionTabs.items(items: _sections);

@widgetbook.UseCase(name: 'Vertical', type: RefractionTabs)
Widget verticalTabs(BuildContext context) =>
    RefractionTabs.items(orientation: Axis.vertical, items: _sections);

const _sections = [
  RefractionTabItem(
    label: 'Profile',
    icon: Icon(Icons.person_outline),
    child: Text('Your picture, your name and what others see of you.'),
  ),
  RefractionTabItem(
    label: 'Security',
    icon: Icon(Icons.lock_outline),
    child: Text('Your password, and the devices where you are signed in.'),
  ),
  RefractionTabItem(
    label: 'Invoices',
    icon: Icon(Icons.receipt_long_outlined),
    enabled: false,
    child: Text('Only the owner of the team sees these.'),
  ),
];
