import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _release = [
  RefractionTimelineItemData(
    id: 'plan',
    title: 'Planned',
    time: '2 January',
    description: 'The work was written down and agreed.',
    status: RefractionTimelineItemStatus.done,
  ),
  RefractionTimelineItemData(
    id: 'build',
    title: 'Built',
    time: '9 January',
    description: 'Both halves are in place.',
    status: RefractionTimelineItemStatus.done,
  ),
  RefractionTimelineItemData(
    id: 'review',
    title: 'In review',
    time: '15 January',
    description: 'Grace Hopper is reading it.',
    status: RefractionTimelineItemStatus.current,
  ),
  RefractionTimelineItemData(
    id: 'ship',
    title: 'Shipping',
    time: '22 January',
    status: RefractionTimelineItemStatus.upcoming,
  ),
];

Widget _wide(Widget child) => SizedBox(width: double.infinity, child: child);

Widget _rtl(Widget child) =>
    Directionality(textDirection: TextDirection.rtl, child: child);

final Map<String, WidgetBuilder> examples = {
  'vertical': (_) => _wide(const RefractionTimeline(items: _release)),
  'horizontal': (_) => _wide(
    const RefractionTimeline(
      items: _release,
      orientation: RefractionTimelineOrientation.horizontal,
    ),
  ),
  'horizontal-short': (_) => _wide(
    RefractionTimeline(
      items: _release.sublist(1, 3),
      orientation: RefractionTimelineOrientation.horizontal,
    ),
  ),
  'plain': (_) => _wide(
    const RefractionTimeline(
      items: [
        RefractionTimelineItemData(id: 'a', title: 'Account opened'),
        RefractionTimelineItemData(id: 'b', title: 'First project made'),
        RefractionTimelineItemData(id: 'c', title: 'First member invited'),
      ],
    ),
  ),
  'long': (_) => _wide(
    const RefractionTimeline(
      items: [
        RefractionTimelineItemData(
          id: 'a',
          title:
              'A very long title of an event that has to wrap over more than one line on a narrow screen',
          time:
              'Thursday 15 January 2026 at a quarter past nine in the morning',
          description:
              'A long description that goes on and on, saying what happened, who did it, why it mattered and what is going to happen next.',
          status: RefractionTimelineItemStatus.current,
        ),
        RefractionTimelineItemData(id: 'b', title: 'Short'),
      ],
    ),
  ),
  'empty': (_) => _wide(const RefractionTimeline(items: [])),
  'rtl': (_) => _wide(_rtl(const RefractionTimeline(items: _release))),
  'rtl-horizontal': (_) => _wide(
    _rtl(
      const RefractionTimeline(
        items: _release,
        orientation: RefractionTimelineOrientation.horizontal,
      ),
    ),
  ),
};
