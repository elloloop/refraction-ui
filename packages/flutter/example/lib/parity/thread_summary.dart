import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _people = [
  RefractionThreadParticipant(name: 'Ada Lovelace'),
  RefractionThreadParticipant(name: 'Grace Hopper'),
  RefractionThreadParticipant(name: 'Alan Turing'),
];
const _many = [
  ..._people,
  RefractionThreadParticipant(name: 'Edsger Dijkstra'),
  RefractionThreadParticipant(name: 'Barbara Liskov'),
];

void _nothing() {}

final Map<String, WidgetBuilder> examples = {
  'replies': (_) => const RefractionThreadSummary(
    participants: _people,
    label: '5 replies',
    detail: 'Last reply 2 hours ago',
    onPressed: _nothing,
  ),
  'many': (_) => const RefractionThreadSummary(
    participants: _many,
    label: '12 replies',
    detail: 'Last reply yesterday',
    onPressed: _nothing,
  ),
  'plain': (_) =>
      const RefractionThreadSummary(label: '1 reply', onPressed: _nothing),
  'long': (_) => const SizedBox(
    width: 280,
    child: RefractionThreadSummary(
      participants: _people,
      label: '128 replies in the discussion about the new release plan',
      detail: 'Last reply on Friday, 9 January at half past nine',
      onPressed: _nothing,
    ),
  ),
  'disabled': (_) => const RefractionThreadSummary(
    participants: _people,
    label: '5 replies',
    detail: 'Thread locked',
    onPressed: null,
  ),
  'size': (_) => const RefractionThreadSummary(
    participants: _people,
    style: RefractionThreadSummaryStyle(avatarSize: 32),
    label: '3 replies',
    detail: 'Today',
    onPressed: _nothing,
  ),
  'rtl': (_) => const Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: RefractionThreadSummary(
          participants: _many,
          label: '12 replies',
          detail: 'Last reply yesterday',
          onPressed: _nothing,
        ),
      ),
    ),
  ),
};
