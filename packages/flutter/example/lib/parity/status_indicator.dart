import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => SizedBox(
  width: 240,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: children,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'types': (_) => _column([
    for (final type in RefractionStatusType.values)
      RefractionStatusIndicator(type: type),
  ]),
  'labels': (_) => _column(const [
    RefractionStatusIndicator(
      type: RefractionStatusType.success,
      label: 'All systems running',
    ),
    RefractionStatusIndicator(
      type: RefractionStatusType.error,
      child: Text('Build failed'),
    ),
    RefractionStatusIndicator(
      type: RefractionStatusType.info,
      label: 'Ada Lovelace is reviewing the change that was sent this morning',
    ),
  ]),
  'dots': (_) => Row(
    spacing: 12,
    children: [
      for (final type in RefractionStatusType.values)
        RefractionStatusIndicator(type: type, showLabel: false),
    ],
  ),
  'pulse': (_) => _column(const [
    RefractionStatusIndicator(
      type: RefractionStatusType.success,
      pulse: true,
      label: 'Live',
    ),
    RefractionStatusIndicator(
      type: RefractionStatusType.pending,
      pulse: false,
      label: 'Queued',
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionStatusIndicator(
        type: RefractionStatusType.success,
        label: 'Online',
      ),
    ]),
  ),
};
