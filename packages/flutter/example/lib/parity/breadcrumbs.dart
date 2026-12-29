import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _basic = [
  BreadcrumbItem(label: 'Home', href: '#home'),
  BreadcrumbItem(label: 'Projects', href: '#projects'),
  BreadcrumbItem(label: 'Analytical Engine'),
];

const _deep = [
  BreadcrumbItem(label: 'Home', href: '#home'),
  BreadcrumbItem(label: 'Library', href: '#library'),
  BreadcrumbItem(label: 'Mathematics', href: '#mathematics'),
  BreadcrumbItem(label: 'Numbers', href: '#numbers'),
  BreadcrumbItem(label: 'Bernoulli', href: '#bernoulli'),
];

const _long = [
  BreadcrumbItem(label: 'Home', href: '#home'),
  BreadcrumbItem(label: 'Correspondence', href: '#letters'),
  BreadcrumbItem(
    label:
        'Notes on the Analytical Engine, with the translator’s remarks on every section of the memoir',
  ),
];

void _go(String href) {}

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => const RefractionBreadcrumbs(items: _basic, onNavigate: _go),
  'path': (_) => const RefractionBreadcrumbs(
    pathname: '/settings/team-members/ada',
    labels: {'ada': 'Ada Lovelace'},
    onNavigate: _go,
  ),
  'shortened': (_) =>
      const RefractionBreadcrumbs(items: _deep, maxItems: 3, onNavigate: _go),
  'separator': (_) => const RefractionBreadcrumbs(
    items: _basic,
    separator: '›',
    onNavigate: _go,
  ),
  'long': (_) => const RefractionBreadcrumbs(items: _long, onNavigate: _go),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: RefractionBreadcrumbs(items: _basic, onNavigate: _go),
    ),
  ),
};
