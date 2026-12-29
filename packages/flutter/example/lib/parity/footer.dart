import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _columns = [
  FooterColumn(
    title: 'Product',
    links: [
      FooterLink(label: 'Pricing', href: '#pricing'),
      FooterLink(label: 'Documents', href: '#documents'),
      FooterLink(label: 'Changes', href: '#changes'),
    ],
  ),
  FooterColumn(
    title: 'Society',
    links: [
      FooterLink(label: 'About us', href: '#about'),
      FooterLink(label: 'Members', href: '#members'),
    ],
  ),
];
const _social = [
  SocialLink(label: 'Letters', href: '#letters'),
  SocialLink(label: 'News', href: '#news'),
];

Widget _footer({
  String? copyright,
  List<FooterColumn> columns = const [],
  List<SocialLink> social = const [],
}) => RefractionFooter(
  year: 2026,
  copyright: copyright,
  columns: columns,
  socialLinks: social,
  onNavigate: (_) {},
);

final Map<String, WidgetBuilder> examples = {
  'full': (_) => _footer(columns: _columns, social: _social),
  'icons': (_) => _footer(
    copyright: '© 2026 Ada Lovelace',
    social: const [
      SocialLink(label: 'Mail', href: '#mail', icon: MailIcon()),
      SocialLink(label: 'Add', href: '#add', icon: PlusIcon()),
    ],
  ),
  'bare': (_) => _footer(),
  'long': (_) => _footer(
    copyright:
        '© 2026 The society for the study of the analytical engine and of everything that was written about it',
    social: _social,
    columns: [
      const FooterColumn(
        title: 'Everything that is kept for the whole society',
        links: [
          FooterLink(
            label: 'Correspondence and collected papers of the members',
            href: '#papers',
          ),
        ],
      ),
      ..._columns,
      const FooterColumn(
        title: 'Events',
        links: [FooterLink(label: 'Meetings', href: '#meetings')],
      ),
      const FooterColumn(
        title: 'Help',
        links: [FooterLink(label: 'Contact', href: '#contact')],
      ),
    ],
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _footer(columns: _columns, social: _social),
  ),
};
