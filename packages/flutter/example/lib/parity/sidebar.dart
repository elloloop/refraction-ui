import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _sections = [
  SidebarSection(
    title: 'Mail',
    items: [
      SidebarItem(label: 'Inbox', href: '#inbox', icon: MailIcon()),
      SidebarItem(label: 'Drafts', href: '#drafts', icon: PlusIcon()),
      SidebarItem(label: 'Archive', href: '#archive', icon: MailIcon()),
      SidebarItem(
        label: 'Administration',
        href: '#admin',
        icon: PlusIcon(),
        roles: ['admin'],
      ),
    ],
  ),
  SidebarSection(
    title: 'Everything that is kept for the whole society',
    items: [
      SidebarItem(
        label: 'Correspondence and collected papers of the members',
        href: '#papers',
        icon: MailIcon(),
      ),
    ],
  ),
];

const _tree = [
  SidebarSection(
    items: [
      SidebarItem(
        label: 'Projects',
        href: '#projects',
        icon: PlusIcon(),
        children: [
          SidebarItem(label: 'Analytical engine', href: '#projects/engine'),
          SidebarItem(label: 'Compiler', href: '#projects/compiler'),
        ],
      ),
      SidebarItem(
        label: 'Settings',
        href: '#settings',
        icon: MailIcon(),
        children: [
          SidebarItem(label: 'Account', href: '#settings/account'),
          SidebarItem(label: 'Members', href: '#settings/members'),
        ],
      ),
    ],
  ),
];

Widget _sidebar(
  List<SidebarSection> sections,
  String currentPath, {
  bool collapsed = false,
}) => RefractionSidebar(
  sections: sections,
  currentPath: currentPath,
  collapsed: collapsed,
  onNavigate: (_) {},
);

final Map<String, WidgetBuilder> examples = {
  'sections': (_) => _sidebar(_sections, '#inbox'),
  'children': (_) => _sidebar(_tree, '#projects/engine'),
  'collapsed': (_) => _sidebar(
    const [
      SidebarSection(
        title: 'Mail',
        items: [
          SidebarItem(label: 'Inbox', href: '#inbox', icon: MailIcon()),
          SidebarItem(label: 'Drafts', href: '#drafts', icon: PlusIcon()),
          SidebarItem(label: 'Archive', href: '#archive'),
        ],
      ),
      SidebarSection(
        title: 'More',
        items: [SidebarItem(label: 'Trash', href: '#trash')],
      ),
    ],
    '#inbox',
    collapsed: true,
  ),
  'plain': (_) => _sidebar(const [
    SidebarSection(
      items: [
        SidebarItem(label: 'Overview', href: '#home'),
        SidebarItem(label: 'Settings', href: '#settings'),
      ],
    ),
  ], '#settings'),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: _sidebar(_tree, '#projects'),
    ),
  ),
};
