import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(Widget child) => SizedBox(
  width: 320,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [child],
  ),
);

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _column(
    const RefractionRatingScale(
      semanticLabel: 'How hard',
      initialValue: 3,
      minLabel: Text('Easy'),
      maxLabel: Text('Hard'),
    ),
  ),
  'none': (_) =>
      _column(const RefractionRatingScale(semanticLabel: 'How hard')),
  'small': (_) => _column(
    const RefractionRatingScale(
      semanticLabel: 'How hard',
      size: RefractionRatingScaleSize.sm,
      initialValue: 2,
      minLabel: Text('Easy'),
      maxLabel: Text('Hard'),
    ),
  ),
  'words': (_) => _column(
    const RefractionRatingScale(
      semanticLabel: 'Opinion',
      initialValue: 2,
      points: [
        RefractionRatingScalePoint(value: 1, label: 'Disagree'),
        RefractionRatingScalePoint(value: 2, label: 'Neutral'),
        RefractionRatingScalePoint(value: 3, label: 'Agree'),
        RefractionRatingScalePoint(value: 4, label: 'Strongly agree'),
      ],
    ),
  ),
  'ten': (_) => _column(
    const RefractionRatingScale(
      semanticLabel: 'Score',
      count: 10,
      initialValue: 8,
      minLabel: Text('Not likely'),
      maxLabel: Text('Very likely'),
    ),
  ),
  'disabled': (_) => _column(
    const RefractionRatingScale(
      semanticLabel: 'How hard',
      disabled: true,
      initialValue: 2,
      minLabel: Text('Easy'),
      maxLabel: Text('Hard'),
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(
      const RefractionRatingScale(
        semanticLabel: 'קושי',
        initialValue: 2,
        minLabel: Text('קל'),
        maxLabel: Text('קשה'),
      ),
    ),
  ),
};
