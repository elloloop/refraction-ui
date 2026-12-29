import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

List<Widget> _items({bool collapsed = false}) => [
  RefractionNavItem(
    collapsed: collapsed,
    label: 'Chats',
    icon: const MailIcon(),
    count: 2,
    selected: true,
    onTap: () {},
  ),
  RefractionNavItem(
    collapsed: collapsed,
    label: 'Drafts',
    icon: const PlusIcon(),
    onTap: () {},
  ),
  RefractionNavItem(
    collapsed: collapsed,
    label: 'Notifications',
    icon: const PlusIcon(),
    activeIcon: const MailIcon(),
    count: 120,
    onTap: () {},
  ),
  RefractionNavItem(
    collapsed: collapsed,
    label: 'Rooms',
    icon: const PlusIcon(),
    liveDot: const RefractionLiveDot(),
    onTap: () {},
  ),
  RefractionNavItem(
    collapsed: collapsed,
    label: 'Correspondence and collected papers of the society',
    icon: const MailIcon(),
    count: 7,
    onTap: () {},
  ),
  RefractionNavItem(
    collapsed: collapsed,
    label: 'Without an icon',
    count: 1,
    onTap: () {},
  ),
];

Widget _list(List<Widget> children) => SizedBox(
  width: 256,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: children,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'list': (_) => _list(_items()),
  'collapsed': (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: _items(collapsed: true),
  ),
  'disabled': (_) => _list(const [
    RefractionNavItem(
      label: 'Archive',
      icon: MailIcon(),
      count: 4,
      onTap: null,
    ),
    RefractionNavItem(
      label: 'Current and disabled',
      icon: PlusIcon(),
      selected: true,
      onTap: null,
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: _list(_items()),
    ),
  ),
};
