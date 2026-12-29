import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _nothing() {}

Widget _narrow(Widget child) => SizedBox(width: 320, child: child);

Widget _full() => const RefractionLinkCard(
  title: 'Documentation',
  href: '#docs',
  description: 'How to add the components to an app.',
  url: 'docs.example.com',
  icon: MailIcon(),
  onTap: _nothing,
);

final Map<String, WidgetBuilder> examples = {
  'full': (_) => _narrow(_full()),
  'plain': (_) => _narrow(
    const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        RefractionLinkCard(
          title: 'Only a title',
          href: '#one',
          onTap: _nothing,
        ),
        RefractionLinkCard(
          title: 'Title and words',
          href: '#two',
          description: 'No address and no icon.',
          onTap: _nothing,
        ),
        RefractionLinkCard(
          title: 'Title and address',
          href: '#three',
          url: 'example.com/notes',
          onTap: _nothing,
        ),
      ],
    ),
  ),
  'long': (_) => const SizedBox(
    width: 288,
    child: RefractionLinkCard(
      href: '#long',
      title:
          'Notes on the analytical engine, with every table that Ada Lovelace drew for it',
      description:
          'A long description that goes on to a second and a third line, and says in full what the page holds.',
      url:
          'example.com/library/notes/on/the/analytical/engine/volume-one/chapter-seven',
      icon: MailIcon(),
      onTap: _nothing,
    ),
  ),
  'disabled': (_) => _narrow(
    const RefractionLinkCard(
      title: 'Archive',
      description: 'Not open yet.',
      url: 'example.com/archive',
      icon: MailIcon(),
    ),
  ),
  'custom': (_) => _narrow(
    const RefractionLinkCard(
      href: '#own',
      onTap: _nothing,
      child: Text('Your own content'),
    ),
  ),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _narrow(_full())),
};
