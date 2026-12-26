import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _sections = [
  SidebarSection(
    items: [
      SidebarItem(
        label: 'Overview',
        href: '/overview',
        icon: Icon(Icons.dashboard_outlined),
      ),
      SidebarItem(
        label: 'Projects',
        href: '/projects',
        icon: Icon(Icons.folder_outlined),
        children: [
          SidebarItem(label: 'Active', href: '/projects/active'),
          SidebarItem(label: 'Archived', href: '/projects/archived'),
        ],
      ),
    ],
  ),
  SidebarSection(
    title: 'Account',
    items: [
      SidebarItem(
        label: 'Settings',
        href: '/settings',
        icon: Icon(Icons.settings_outlined),
      ),
    ],
  ),
];

Widget _sidebar({required String at, bool collapsed = false}) {
  var path = at;
  return SizedBox(
    height: 480,
    child: StatefulBuilder(
      builder: (context, setState) => RefractionSidebar(
        sections: _sections,
        currentPath: path,
        collapsed: collapsed,
        onNavigate: (href) => setState(() => path = href),
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Default', type: RefractionSidebar)
Widget defaultSidebar(BuildContext context) => _sidebar(at: '/overview');

@widgetbook.UseCase(name: 'Items below an item', type: RefractionSidebar)
Widget nestedSidebar(BuildContext context) => _sidebar(at: '/projects/active');

@widgetbook.UseCase(name: 'Icons only', type: RefractionSidebar)
Widget collapsedSidebar(BuildContext context) =>
    _sidebar(at: '/overview', collapsed: true);
