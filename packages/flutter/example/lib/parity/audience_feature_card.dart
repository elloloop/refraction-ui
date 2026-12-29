import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}

Widget _full() => const RefractionAudienceFeatureCard(
  kicker: Text('FOR TEAMS'),
  title: Text('Ship together'),
  body: Text(
    'Reviews, comments and history in one place, for everyone on the team.',
  ),
  footer: Text('Free for up to 5 people'),
);

final Map<String, WidgetBuilder> examples = {
  'full': (_) => SizedBox(width: 320, child: _full()),
  'bare': (_) => const SizedBox(
    width: 320,
    child: RefractionAudienceFeatureCard(
      title: Text('Just a title'),
      body: Text('And a body.'),
    ),
  ),
  'row': (_) => const RefractionCardGrid(
    children: [
      RefractionAudienceFeatureCard(
        kicker: Text('FOR STUDENTS'),
        title: Text('Learn'),
        body: Text('Short lessons.'),
        footer: Text('Free'),
      ),
      RefractionAudienceFeatureCard(
        kicker: Text('FOR TEACHERS'),
        title: Text('Teach'),
        body: Text(
          'Build a course from your own notes, set work, and see where each student got stuck.',
        ),
        footer: Text(r'From $9 a month'),
      ),
      RefractionAudienceFeatureCard(
        title: Text('Run a school'),
        body: Text('Seats and reports.'),
        footer: RefractionButton(
          variant: RefractionButtonVariant.outline,
          size: RefractionButtonSize.sm,
          onPressed: _nothing,
          child: Text('Read more'),
        ),
      ),
    ],
  ),
  'long': (_) => const SizedBox(
    width: 288,
    child: RefractionAudienceFeatureCard(
      kicker: Text('FOR ORGANISATIONS WITH MANY TEAMS IN MANY PLACES'),
      title: Text(
        'Everything the analytical engine workshop needs to work as one',
      ),
      body: Text(
        'Ada Lovelace and Grace Hopper wrote these notes together over several long afternoons.',
      ),
      footer: Text(
        'Prices depend on the number of people, the number of places and how long you sign for.',
      ),
    ),
  ),
  'natural': (_) => const RefractionAudienceFeatureCard(
    title: Text('No width'),
    body: Text('A card as it comes.'),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(width: 320, child: _full()),
  ),
};
