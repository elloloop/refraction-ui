import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _lede = 'Write a lesson, try it yourself and hand it to your class.';
const _long =
    'Everything that happened in your workspace since the beginning of the year, in one place';
const _longLede =
    'Read what changed, who changed it and when, then decide what to do next. Older entries stay here for as long as the workspace does, and nothing is ever removed without a note.';

const _start = RefractionSectionHead(
  align: RefractionSectionHeadAlign.left,
  kicker: Text('HOW IT WORKS'),
  title: Text('Three steps to your first lesson'),
  lede: Text(_lede),
);

final Map<String, WidgetBuilder> examples = {
  'centered': (context) => const RefractionSectionHead(
    kicker: Text('HOW IT WORKS'),
    title: Text('Three steps to your first lesson'),
    lede: Text(_lede),
  ),
  'start': (context) => _start,
  'title-only': (context) =>
      const RefractionSectionHead(title: Text('Questions people ask')),
  'long': (context) => const RefractionSectionHead(
    kicker: Text('EVERYTHING THAT CHANGED IN YOUR WORKSPACE'),
    title: Text(_long),
    lede: Text(_longLede),
  ),
  'kicker-and-title': (context) => const RefractionSectionHead(
    align: RefractionSectionHeadAlign.left,
    kicker: Text('Pricing'),
    title: Text('One price for the whole school'),
  ),
  'stacked': (context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RefractionSectionHead(
        align: RefractionSectionHeadAlign.left,
        title: Text('First section'),
        lede: Text('The words below the first heading.'),
      ),
      RefractionSectionHead(
        align: RefractionSectionHeadAlign.left,
        title: Text('Second section'),
        lede: Text('The words below the second heading.'),
      ),
    ],
  ),
  'rtl': (context) =>
      const Directionality(textDirection: TextDirection.rtl, child: _start),
};
