import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _star = ParityIcon(_drawStar);

void _drawStar(Path path) => path
  ..moveTo(12, 3)
  ..lineTo(14.5, 9)
  ..lineTo(21, 9.5)
  ..lineTo(16, 13.7)
  ..lineTo(17.6, 20)
  ..lineTo(12, 16.6)
  ..lineTo(6.4, 20)
  ..lineTo(8, 13.7)
  ..lineTo(3, 9.5)
  ..lineTo(9.5, 9)
  ..close();

Widget _column(List<Widget> children, {double width = 560}) => ConstrainedBox(
  constraints: BoxConstraints(maxWidth: width),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: children,
  ),
);

Widget _row(List<Widget> children) => Wrap(
  spacing: 24,
  runSpacing: 24,
  crossAxisAlignment: WrapCrossAlignment.end,
  children: children,
);

Widget _circle(
  double value,
  String? label, {
  ProgressDisplaySize? size,
  String? name,
}) => RefractionProgressDisplay(
  type: ProgressDisplayType.circular,
  size: size,
  value: value,
  label: label,
  semanticLabel: name,
);

const _stats = [
  RefractionStat(label: 'Lessons done', value: '18'),
  RefractionStat(
    label: 'Right answers',
    value: '94%',
    color: RefractionStatColor.primary,
  ),
  RefractionStat(
    label: 'Streak',
    value: '12',
    color: RefractionStatColor.success,
  ),
  RefractionStat(
    label: 'To review',
    value: '7',
    color: RefractionStatColor.warning,
  ),
  RefractionStat(
    label: 'Missed',
    value: '3',
    color: RefractionStatColor.destructive,
  ),
];

const _badges = [
  RefractionProgressBadge(
    name: 'First week',
    description: 'Learned seven days in a row',
    icon: _star,
    isUnlocked: true,
  ),
  RefractionProgressBadge(name: 'Quick study', icon: _star, isUnlocked: true),
  RefractionProgressBadge(
    name: 'Hundred right answers in one sitting',
    icon: _star,
    isUnlocked: false,
  ),
  RefractionProgressBadge(name: 'Night owl', icon: _star, isUnlocked: false),
  RefractionProgressBadge(name: 'Mentor', icon: Text('#1'), isUnlocked: false),
];

const _notes =
    'Reading the whole of the notes on the analytical engine, with every table in them';

final Map<String, WidgetBuilder> examples = {
  'bars': (_) => _column(const [
    RefractionProgressDisplay(
      value: 18,
      max: 25,
      size: ProgressDisplaySize.sm,
      label: 'Small',
    ),
    RefractionProgressDisplay(value: 18, max: 25, label: 'Medium'),
    RefractionProgressDisplay(
      value: 18,
      max: 25,
      size: ProgressDisplaySize.lg,
      label: 'Large',
    ),
    RefractionProgressDisplay(value: 0, label: 'Not begun'),
    RefractionProgressDisplay(value: 100, label: 'All done'),
    RefractionProgressDisplay(value: 150, label: 'Past the end'),
    RefractionProgressDisplay(value: 40, semanticLabel: 'Upload'),
  ]),
  'circles': (_) => _row([
    _circle(25, 'Small', size: ProgressDisplaySize.sm),
    _circle(60, 'Medium'),
    _circle(75, 'Large', size: ProgressDisplaySize.lg),
    _circle(0, 'None'),
    _circle(98, 'Nearly'),
    _circle(100, 'Done'),
    _circle(40, null, name: 'Upload'),
  ]),
  'stats': (_) => _column([
    RefractionStatsGrid(
      stats: [
        for (final stat in _stats)
          RefractionStat(
            label: stat.label,
            value: stat.value,
            color: stat.color,
            icon: _star,
          ),
      ],
    ),
  ]),
  'stats-plain': (_) => _column([
    RefractionStatsGrid(columns: 2, stats: _stats.sublist(0, 3)),
    const RefractionStatsGrid(
      columns: 4,
      stats: [
        RefractionStat(
          label: 'Money raised for the school library',
          value: r'$12,480,300.50',
        ),
        RefractionStat(label: 'Readers', value: '1,204'),
        RefractionStat(label: 'Books', value: '312'),
        RefractionStat(label: 'Rooms', value: '4'),
      ],
    ),
  ]),
  'badges': (_) => _column([
    const RefractionBadgeDisplay(badges: _badges),
    RefractionBadgeDisplay(
      columns: 3,
      lockedLabel: 'Not yet',
      badges: _badges.sublist(1, 4),
    ),
  ]),
  'long': (_) => _column(width: 320, const [
    RefractionProgressDisplay(value: 40, label: _notes),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: RefractionProgressDisplay(
        type: ProgressDisplayType.circular,
        value: 40,
        label: _notes,
      ),
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      const RefractionProgressDisplay(value: 30, label: 'Lessons'),
      _row(const [
        RefractionProgressDisplay(
          type: ProgressDisplayType.circular,
          value: 30,
          label: 'Lessons',
        ),
      ]),
      RefractionStatsGrid(stats: _stats.sublist(0, 3)),
      RefractionBadgeDisplay(badges: _badges.sublist(0, 3)),
    ]),
  ),
};
