import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _links = [
  NavLink(label: 'Home', href: '#home'),
  NavLink(label: 'Docs', href: '#docs'),
  NavLink(label: 'Pricing', href: '#pricing'),
];

const _logo = Text('Notebook', style: TextStyle(fontWeight: FontWeight.w600));

Widget _signIn() => RefractionButton(
  size: RefractionButtonSize.sm,
  onPressed: () {},
  child: const Text('Sign in'),
);

const _below = Padding(
  padding: EdgeInsets.only(top: 288),
  child: Text(
    'Text below the bar',
    style: TextStyle(fontSize: 14, height: 20 / 14),
  ),
);

Widget _bar({
  RefractionNavbarVariant variant = RefractionNavbarVariant.blur,
  Widget? logo = _logo,
  List<NavLink> links = _links,
  String? currentPath = '#home',
  bool actions = true,
  bool compact = false,
}) => RefractionNavbar(
  variant: variant,
  logo: logo,
  links: links,
  currentPath: currentPath,
  actions: actions ? _signIn() : null,
  forceMobileLayout: compact,
  onNavigate: (_) {},
);

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 16,
  children: children,
);

Widget _page(Widget bar) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    bar,
    const Align(alignment: AlignmentDirectional.centerStart, child: _below),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'full': (_) => _bar(currentPath: '#docs'),
  'icons': (_) => _bar(
    currentPath: '#new',
    actions: false,
    links: const [
      NavLink(label: 'New', href: '#new', icon: PlusIcon()),
      NavLink(label: 'Messages', href: '#messages', icon: MailIcon()),
    ],
  ),
  'variants': (_) => _column([
    for (final variant in RefractionNavbarVariant.values)
      _bar(variant: variant),
  ]),
  'long': (_) => _column([
    _bar(
      logo: const Text(
        'The notebook of the analytical engine society',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
      links: const [
        NavLink(label: 'Correspondence and collected papers', href: '#papers'),
        NavLink(
          label: 'Minutes of the annual general meeting',
          href: '#minutes',
        ),
      ],
      currentPath: '#papers',
    ),
    _bar(logo: null, actions: false),
    _bar(currentPath: null, actions: false),
  ]),
  'compact': (_) => _page(_bar(currentPath: '#docs', compact: true)),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _page(_bar(currentPath: '#docs')),
  ),
};
