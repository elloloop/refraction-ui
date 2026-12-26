import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _links = [
  NavLink(label: 'Trips', href: '/trips'),
  NavLink(label: 'Guides', href: '/guides'),
  NavLink(label: 'Prices', href: '/prices'),
];

@widgetbook.UseCase(name: 'Default', type: RefractionNavbar)
Widget defaultNavbar(BuildContext context) => RefractionNavbar(
  logo: const Text('Northwind'),
  links: _links,
  currentPath: '/trips',
  onNavigate: (_) {},
  actions: RefractionButton(
    size: RefractionButtonSize.sm,
    onPressed: () {},
    child: const Text('Book'),
  ),
);

@widgetbook.UseCase(name: 'On a phone', type: RefractionNavbar)
Widget narrowNavbar(BuildContext context) => SizedBox(
  width: 400,
  height: 320,
  child: Align(
    alignment: Alignment.topCenter,
    child: RefractionNavbar(
      logo: const Text('Northwind'),
      links: _links,
      currentPath: '/trips',
      onNavigate: (_) {},
      forceMobileLayout: true,
    ),
  ),
);

@widgetbook.UseCase(name: 'Variants over a picture', type: RefractionNavbar)
Widget navbarVariants(BuildContext context) => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: 24,
  children: [
    for (final variant in RefractionNavbarVariant.values)
      Container(
        height: 120,
        alignment: Alignment.topCenter,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.refractionColors.accent,
              context.refractionColors.primary,
            ],
          ),
        ),
        child: RefractionNavbar(
          logo: Text(variant.name),
          links: _links,
          currentPath: '/guides',
          onNavigate: (_) {},
          variant: variant,
        ),
      ),
  ],
);
