import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

final List<RefractionTimelineItemData> _demoEvents = const [
  RefractionTimelineItemData(
    id: '1',
    title: 'Created proposal',
    time: '2 hours ago',
    description: 'Drafted and sent project proposal for review.',
    status: RefractionTimelineItemStatus.done,
  ),
  RefractionTimelineItemData(
    id: '2',
    title: 'Client feedback',
    time: '1 hour ago',
    description: 'Reviewed adjustments requested by client.',
    status: RefractionTimelineItemStatus.current,
  ),
  RefractionTimelineItemData(
    id: '3',
    title: 'Contract signing',
    time: 'Tomorrow',
    description: 'Final signing and kickoff.',
    status: RefractionTimelineItemStatus.upcoming,
  ),
];

@widgetbook.UseCase(name: 'Vertical', type: RefractionTimeline)
Widget verticalTimeline(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(24.0),
    child: RefractionTimeline(
      items: _demoEvents,
      orientation: RefractionTimelineOrientation.vertical,
    ),
  );
}

@widgetbook.UseCase(name: 'Horizontal', type: RefractionTimeline)
Widget horizontalTimeline(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(24.0),
    child: RefractionTimeline(
      items: _demoEvents,
      orientation: RefractionTimelineOrientation.horizontal,
    ),
  );
}

@widgetbook.UseCase(
  name: 'Horizontal, in little room',
  type: RefractionTimeline,
)
Widget narrowTimeline(BuildContext context) {
  return SizedBox(
    width: 300,
    child: Padding(
      padding: const EdgeInsets.all(24.0),
      child: RefractionTimeline(
        items: _demoEvents,
        orientation: RefractionTimelineOrientation.horizontal,
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Your own events', type: RefractionTimeline)
Widget customTimeline(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(24.0),
    child: RefractionTimeline(
      items: _demoEvents,
      semanticLabel: 'Contract',
      renderItem: (context, item, index, isLast) => index == 0
          ? Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                spacing: 12,
                children: [
                  const RefractionAvatar(fallbackText: 'Mia Chen', size: 24),
                  Expanded(child: Text(item.title)),
                ],
              ),
            )
          : RefractionTimelineItem(item: item, isLast: isLast),
    ),
  );
}

@widgetbook.UseCase(name: 'Branded', type: RefractionTimeline)
Widget brandedTimeline(BuildContext context) {
  final colors = context.refractionColors;
  return Padding(
    padding: const EdgeInsets.all(24.0),
    child: RefractionTimeline(
      items: _demoEvents,
      style: RefractionTimelineStyle(
        markerSize: 8,
        markerRadius: BorderRadius.circular(2),
        connectorWidth: 1,
        connectorGap: 0,
        itemGap: 16,
        haloWidth: 0,
        titleStyle: const TextStyle(fontWeight: FontWeight.w600),
        statuses: {
          RefractionTimelineItemStatus.current: RefractionTimelineStyle(
            markerBackground: colors.primary,
          ),
        },
      ),
    ),
  );
}
