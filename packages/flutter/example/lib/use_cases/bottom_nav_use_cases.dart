import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionBottomNav)
Widget defaultBottomNav(BuildContext context) {
  return SizedBox(
    width: 400,
    child: RefractionBottomNav(
      currentPath: '/home',
      onNavigate: (_) {},
      tabs: const [
        NavTab(label: 'Home', href: '/home', icon: Icon(Icons.home_outlined)),
        NavTab(label: 'Search', href: '/search', icon: Icon(Icons.search)),
        NavTab(
          label: 'Notifications',
          href: '/notifications',
          icon: Icon(Icons.notifications_outlined),
        ),
        NavTab(
          label: 'Profile',
          href: '/profile',
          icon: Icon(Icons.person_outline),
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'With Active Icons', type: RefractionBottomNav)
Widget activeIconsBottomNav(BuildContext context) {
  return SizedBox(
    width: 400,
    child: RefractionBottomNav(
      currentPath: '/search',
      onNavigate: (_) {},
      tabs: const [
        NavTab(
          label: 'Home',
          href: '/home',
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
        ),
        NavTab(
          label: 'Search',
          href: '/search',
          icon: Icon(Icons.search_outlined),
          activeIcon: Icon(Icons.search),
        ),
        NavTab(
          label: 'Profile',
          href: '/profile',
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Counts, icons only', type: RefractionBottomNav)
Widget iconsOnlyBottomNav(BuildContext context) => SizedBox(
  width: 400,
  child: RefractionBottomNav(
    currentPath: '/home',
    showLabels: false,
    onNavigate: (_) {},
    tabs: const [
      NavTab(label: 'Home', href: '/home', icon: Icon(Icons.home_outlined)),
      NavTab(
        label: 'Inbox',
        href: '/inbox',
        icon: Icon(Icons.inbox_outlined),
        count: 3,
      ),
      NavTab(
        label: 'Profile',
        href: '/profile',
        icon: Icon(Icons.person_outline),
      ),
    ],
  ),
);
