import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _tabs = [
  NavTab(label: 'Home', href: '#home', icon: PlusIcon()),
  NavTab(label: 'Search', href: '#search', icon: PlusIcon()),
  NavTab(label: 'Inbox', href: '#inbox', icon: MailIcon(), count: 3),
  NavTab(label: 'Profile', href: '#profile', icon: PlusIcon()),
];

Widget _bar(List<NavTab> tabs, String currentPath, {bool showLabels = true}) =>
    RefractionBottomNav(
      tabs: tabs,
      currentPath: currentPath,
      showLabels: showLabels,
      onNavigate: (_) {},
    );

final Map<String, WidgetBuilder> examples = {
  'bar': (_) => _bar(_tabs, '#inbox'),
  'variants': (_) => Column(
    spacing: 16,
    children: [
      _bar(_tabs, '#home', showLabels: false),
      _bar(const [
        NavTab(label: 'Chats', href: '#chats', count: 120),
        NavTab(label: 'Calls', href: '#calls', count: 0),
        NavTab(label: 'People', href: '#people'),
      ], '#chats'),
      _bar(const [
        NavTab(
          label: 'Inbox',
          href: '#inbox',
          icon: PlusIcon(),
          activeIcon: MailIcon(),
          count: 120,
        ),
        NavTab(
          label: 'Drafts',
          href: '#drafts',
          icon: PlusIcon(),
          activeIcon: MailIcon(),
        ),
      ], '#inbox'),
    ],
  ),
  'long': (_) => _bar(const [
    NavTab(
      label: 'Correspondence and collected papers',
      href: '#papers',
      icon: MailIcon(),
    ),
    NavTab(
      label: 'Minutes of the general meeting',
      href: '#minutes',
      icon: PlusIcon(),
    ),
    NavTab(label: 'Members', href: '#members', icon: PlusIcon()),
    NavTab(label: 'Events', href: '#events', icon: PlusIcon()),
    NavTab(label: 'Settings', href: '#settings', icon: PlusIcon()),
  ], '#papers'),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _bar(_tabs, '#home')),
};
