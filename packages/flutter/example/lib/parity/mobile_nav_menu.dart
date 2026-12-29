import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _pages = ['Home', 'Documents', 'Settings'];

Widget _menu({
  bool defaultOpen = false,
  bool icons = false,
  List<String> links = _pages,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    RefractionMobileNavMenu(
      defaultOpen: defaultOpen,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Notebook', style: TextStyle(fontWeight: FontWeight.w600)),
            RefractionMobileNavTrigger(),
          ],
        ),
        RefractionMobileNavContent(
          children: [
            for (final (index, page) in links.indexed)
              RefractionMobileNavLink(
                label: page,
                icon: !icons
                    ? null
                    : index == 0
                    ? const PlusIcon()
                    : const MailIcon(),
                selected: index == 0,
                onPressed: () {},
              ),
          ],
        ),
      ],
    ),
    const Padding(
      padding: EdgeInsets.only(top: 16),
      child: Text(
        'Text below the menu',
        style: TextStyle(fontSize: 14, height: 20 / 14),
      ),
    ),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'menu': (_) => _menu(),
  'default-open': (_) => _menu(defaultOpen: true, icons: true),
  'long': (_) => _menu(
    defaultOpen: true,
    links: const [
      'Correspondence and collected papers of all the members of the society',
      'Minutes',
    ],
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _menu(defaultOpen: true, icons: true),
  ),
};
