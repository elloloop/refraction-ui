import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Linear (Default)', type: RefractionProgressDisplay)
Widget linearDefault(BuildContext context) {
  return const SizedBox(
    width: 300,
    child: RefractionProgressDisplay(value: 0.6, label: 'Uploading...'),
  );
}

@widgetbook.UseCase(name: 'Linear (No Label)', type: RefractionProgressDisplay)
Widget linearNoLabel(BuildContext context) {
  return const SizedBox(
    width: 300,
    child: RefractionProgressDisplay(value: 0.8),
  );
}

@widgetbook.UseCase(name: 'Circular', type: RefractionProgressDisplay)
Widget circular(BuildContext context) {
  return const RefractionProgressDisplay(
    value: 0.45,
    type: ProgressDisplayType.circular,
    label: 'Processing',
  );
}

@widgetbook.UseCase(
  name: 'Circular (No Label)',
  type: RefractionProgressDisplay,
)
Widget circularNoLabel(BuildContext context) {
  return const RefractionProgressDisplay(
    value: 0.75,
    type: ProgressDisplayType.circular,
  );
}

@widgetbook.UseCase(name: 'Custom Color', type: RefractionProgressDisplay)
Widget customColor(BuildContext context) {
  return const SizedBox(
    width: 300,
    child: RefractionProgressDisplay(
      value: 1.0,
      label: 'Completed',
      color: Colors.green,
    ),
  );
}

@widgetbook.UseCase(name: 'Sizes', type: RefractionProgressDisplay)
Widget progressSizes(BuildContext context) {
  return SizedBox(
    width: 300,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        for (final size in ProgressDisplaySize.values)
          RefractionProgressDisplay(
            value: 18,
            max: 25,
            size: size,
            label: 'Lessons, ${size.name}',
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final size in ProgressDisplaySize.values)
              RefractionProgressDisplay(
                value: 18,
                max: 25,
                size: size,
                type: ProgressDisplayType.circular,
                label: size.name,
              ),
          ],
        ),
      ],
    ),
  );
}

const _stats = [
  RefractionStat(label: 'Users', value: '1,234'),
  RefractionStat(
    label: 'Sessions',
    value: '5120',
    color: RefractionStatColor.primary,
  ),
  RefractionStat(
    label: 'Revenue',
    value: '\$12.4k',
    color: RefractionStatColor.success,
  ),
  RefractionStat(
    label: 'Day streak',
    value: '7',
    icon: Text('🔥'),
    color: RefractionStatColor.warning,
  ),
  RefractionStat(
    label: 'Errors',
    value: '23',
    icon: Icon(Icons.error_outline),
    color: RefractionStatColor.destructive,
  ),
];

const _badges = [
  RefractionProgressBadge(
    name: 'First week',
    description: 'Learned on seven days in a row',
    icon: Text('🔥'),
    isUnlocked: true,
  ),
  RefractionProgressBadge(
    name: 'Quick start',
    description: 'Finished five lessons in one day',
    icon: Text('🚀'),
    isUnlocked: true,
  ),
  RefractionProgressBadge(
    name: 'Course done',
    description: 'Finished every lesson of the course',
    icon: Text('🏆'),
    isUnlocked: false,
  ),
];

@widgetbook.UseCase(name: 'Every colour', type: RefractionStatsGrid)
Widget statsGridColors(BuildContext context) =>
    const SizedBox(width: 560, child: RefractionStatsGrid(stats: _stats));

@widgetbook.UseCase(name: 'In little room', type: RefractionStatsGrid)
Widget statsGridNarrow(BuildContext context) =>
    const SizedBox(width: 256, child: RefractionStatsGrid(stats: _stats));

@widgetbook.UseCase(name: 'Unlocked and locked', type: RefractionBadgeDisplay)
Widget badgeDisplay(BuildContext context) =>
    const SizedBox(width: 560, child: RefractionBadgeDisplay(badges: _badges));

@widgetbook.UseCase(name: 'Branded', type: RefractionProgressDisplay)
Widget progressBranded(BuildContext context) {
  final colors = context.refractionColors;
  return SizedBox(
    width: 560,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 24,
      children: [
        RefractionStatsGrid(
          stats: _stats.sublist(0, 3),
          style: RefractionStatsGridStyle(
            gap: 2,
            borderWidth: 0,
            borderRadius: BorderRadius.zero,
            background: colors.muted,
            foreground: colors.foreground,
            shadow: const [],
            valueStyle: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
        RefractionProgressDisplay(
          value: 0.6,
          semanticLabel: 'Course',
          style: RefractionProgressDisplayStyle(
            color: colors.foreground,
            height: 2,
            borderRadius: BorderRadius.zero,
          ),
        ),
        RefractionBadgeDisplay(
          badges: _badges,
          style: RefractionBadgeDisplayStyle(
            gap: 2,
            borderRadius: BorderRadius.zero,
            background: colors.muted,
            foreground: colors.foreground,
            borderColor: colors.foreground,
            shadow: const [],
          ),
        ),
      ],
    ),
  );
}
