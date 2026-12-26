import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _app({
  bool headerBesideSidebar = false,
  bool collapsedOnTablet = false,
}) => RefractionAppShell(
  headerBesideSidebar: headerBesideSidebar,
  leftSidebarCollapsedOnTablet: collapsedOnTablet,
  leftSidebar: const RefractionSidebar(
    currentPath: '/orders',
    sections: [
      SidebarSection(
        items: [
          SidebarItem(
            label: 'Orders',
            href: '/orders',
            icon: Icon(Icons.inbox_outlined),
          ),
          SidebarItem(
            label: 'Customers',
            href: '/customers',
            icon: Icon(Icons.people_outlined),
          ),
        ],
      ),
    ],
  ),
  header: RefractionAppShellHeader(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Orders'),
        Builder(
          builder: (context) => RefractionButton(
            variant: RefractionButtonVariant.outline,
            size: RefractionButtonSize.sm,
            onPressed: RefractionAppShell.of(context)!.toggleLeftSidebar,
            child: const Text('Sidebar'),
          ),
        ),
      ],
    ),
  ),
  mobileNav: RefractionBottomNav(
    currentPath: '/orders',
    onNavigate: (_) {},
    tabs: const [
      NavTab(
        label: 'Orders',
        href: '/orders',
        icon: Icon(Icons.inbox_outlined),
      ),
      NavTab(
        label: 'Customers',
        href: '/customers',
        icon: Icon(Icons.people_outlined),
      ),
    ],
  ),
  content: const RefractionAppShellContent(
    child: Text('Twelve orders wait to be sent.'),
  ),
);

@widgetbook.UseCase(name: 'Header beside the sidebar', type: RefractionAppShell)
Widget appShell(BuildContext context) => _app(headerBesideSidebar: true);

@widgetbook.UseCase(name: 'Header above the sidebar', type: RefractionAppShell)
Widget appShellHeaderAbove(BuildContext context) => _app();

@widgetbook.UseCase(name: 'Collapsed on a tablet', type: RefractionAppShell)
Widget appShellTablet(BuildContext context) =>
    _app(headerBesideSidebar: true, collapsedOnTablet: true);

@widgetbook.UseCase(name: 'Default', type: RefractionPageShell)
Widget pageShell(BuildContext context) => const RefractionPageShell(
  nav: RefractionPageShellNav(child: Text('Acme')),
  footer: RefractionPageShellFooter(
    children: [Text('Product'), Text('Company'), Text('Help'), Text('Legal')],
  ),
  children: [
    RefractionPageShellSection(child: Text('A page for everybody')),
    RefractionPageShellSection(
      background: RefractionPageSectionBackground.muted,
      child: Text('What it does'),
    ),
    RefractionPageShellSection(
      background: RefractionPageSectionBackground.primary,
      child: Text('Start today'),
    ),
  ],
);

Widget _signIn(RefractionAuthShellPosition position) => RefractionAuthShell(
  position: position,
  semanticLabel: 'Sign in',
  child: RefractionAuthShellCard(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const Text('Sign in'),
        const RefractionInput(placeholder: 'you@example.com'),
        RefractionButton(onPressed: () {}, child: const Text('Go on')),
      ],
    ),
  ),
);

@widgetbook.UseCase(name: 'Default', type: RefractionAuthShell)
Widget authShell(BuildContext context) =>
    _signIn(RefractionAuthShellPosition.center);

@widgetbook.UseCase(name: 'At the start', type: RefractionAuthShell)
Widget authShellAtStart(BuildContext context) =>
    _signIn(RefractionAuthShellPosition.left);
