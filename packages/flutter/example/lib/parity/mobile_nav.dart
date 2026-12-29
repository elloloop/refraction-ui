import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _items = [
  RefractionMobileNavItem(
    label: 'Home',
    icon: PlusIcon(),
    value: '#home',
    href: '#home',
  ),
  RefractionMobileNavItem(
    label: 'Search',
    icon: PlusIcon(),
    value: '#search',
    href: '#search',
  ),
  RefractionMobileNavItem(
    label: 'Inbox',
    icon: PlusIcon(),
    activeIcon: MailIcon(),
    value: '#inbox',
    href: '#inbox',
  ),
];

Widget _bar(String value, {bool showLabels = true, bool isHeader = false}) =>
    RefractionMobileNav<String>(
      items: _items,
      selectedValue: value,
      showLabels: showLabels,
      isHeader: isHeader,
      onSelect: (_) {},
    );

final Map<String, WidgetBuilder> examples = {
  'bar': (_) => _bar('#inbox'),
  'icons-only': (_) => _bar('#home', showLabels: false),
  'header': (_) => _bar('#home', isHeader: true),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _bar('#home')),
};
