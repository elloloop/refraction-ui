import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class AppShellPage extends StatelessWidget {
  const AppShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('App Shell', style: theme.resolvedTypography.display),
        const SizedBox(height: 12),
        Text(
          'The frame of an app: a header, a sidebar that becomes a drawer on a '
          'phone, the page, and a bar at the bottom of a phone.',
          style: theme.resolvedTypography.body.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          height: 600,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: RefractionAppShell(
            header: RefractionAppShellHeader(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Brand', style: theme.resolvedTypography.label),
                  Builder(
                    builder: (context) => RefractionButton(
                      variant: RefractionButtonVariant.outline,
                      size: RefractionButtonSize.sm,
                      onPressed: RefractionAppShell.of(context)!
                          .toggleLeftSidebar,
                      child: const Text('Sidebar'),
                    ),
                  ),
                ],
              ),
            ),
            mobileNav: const RefractionAppShellMobileNav(
              children: [Icon(Icons.home), Icon(Icons.dashboard)],
            ),
            leftSidebar: const RefractionSidebar(
              currentPath: '/home',
              sections: [
                SidebarSection(
                  title: 'Overview',
                  items: [
                    SidebarItem(
                      label: 'Home',
                      href: '/home',
                      icon: Icon(Icons.home),
                    ),
                    SidebarItem(
                      label: 'Dashboard',
                      href: '/dashboard',
                      icon: Icon(Icons.dashboard),
                    ),
                  ],
                ),
                SidebarSection(
                  title: 'Settings',
                  items: [
                    SidebarItem(
                      label: 'Account',
                      href: '/account',
                      icon: Icon(Icons.person),
                    ),
                  ],
                ),
              ],
            ),
            content: const RefractionAppShellContent(
              maxWidth: 896,
              child: Text('Main content area'),
            ),
          ),
        ),
      ],
    );
  }
}
