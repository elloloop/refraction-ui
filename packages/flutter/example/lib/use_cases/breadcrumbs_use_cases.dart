import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionBreadcrumbs)
Widget defaultBreadcrumbs(BuildContext context) {
  return RefractionBreadcrumbs(
    onNavigate: (_) {},
    items: const [
      BreadcrumbItem(label: 'Home', href: '/'),
      BreadcrumbItem(label: 'Docs', href: '/docs'),
      BreadcrumbItem(label: 'Components', href: '/docs/components'),
      BreadcrumbItem(label: 'Breadcrumbs'),
    ],
  );
}

@widgetbook.UseCase(name: 'Custom Separator', type: RefractionBreadcrumbs)
Widget customSeparatorBreadcrumbs(BuildContext context) {
  return RefractionBreadcrumbs(
    separator: '›',
    onNavigate: (_) {},
    items: const [
      BreadcrumbItem(label: 'Store', href: '/store'),
      BreadcrumbItem(label: 'Books', href: '/store/books'),
      BreadcrumbItem(label: 'Design Systems'),
    ],
  );
}

@widgetbook.UseCase(name: 'From a path, shortened', type: RefractionBreadcrumbs)
Widget pathBreadcrumbs(BuildContext context) {
  return RefractionBreadcrumbs(
    pathname: '/workspace/projects/website/settings/team-members',
    labels: const {'team-members': 'People'},
    maxItems: 3,
    onNavigate: (_) {},
  );
}
