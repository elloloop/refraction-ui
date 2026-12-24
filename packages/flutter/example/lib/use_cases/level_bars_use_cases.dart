import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _levels = [0.3, 0.7, 0.5, 1.0, 0.6, 0.85, 0.4, 0.9, 0.55, 0.75, 0.35];

@widgetbook.UseCase(name: 'Exact and tapered', type: RefractionLevelBars)
Widget defaultLevelBars(BuildContext context) {
  return Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 32,
      children: [
        const RefractionLevelBars(levels: _levels, label: 'Recording level'),
        RefractionLevelBars(
          levels: _levels,
          taper: true,
          color: context.refractionColors.destructive,
          height: 32,
          label: 'Recording level, tapered',
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Live level', type: RefractionLiveLevelBars)
Widget liveLevelBars(BuildContext context) => const _LiveLevel();

/// Stands in for a microphone: drag the slider to change the level.
class _LiveLevel extends StatefulWidget {
  const _LiveLevel();

  @override
  State<_LiveLevel> createState() => _LiveLevelState();
}

class _LiveLevelState extends State<_LiveLevel> {
  double _level = 0.6;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          RefractionLiveLevelBars(level: _level, label: 'Microphone level'),
          SizedBox(
            width: 240,
            child: Slider(
              value: _level,
              onChanged: (next) => setState(() => _level = next),
            ),
          ),
        ],
      ),
    );
  }
}
