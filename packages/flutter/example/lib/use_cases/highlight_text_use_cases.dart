import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Search results', type: RefractionHighlightText)
Widget defaultHighlightText(BuildContext context) {
  final style = context.refractionTheme.textStyle.copyWith(fontSize: 14);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      RefractionHighlightText(
        'Crème brûlée recipe',
        terms: const ['creme'],
        style: style,
      ),
      RefractionHighlightText(
        'The cat sat beside the concatenation',
        terms: const ['cat'],
        wholeWord: true,
        style: style,
      ),
      RefractionHighlightText(
        'Release notes for the spring release',
        terms: RefractionHighlightText.splitQuery('release spring'),
        style: style,
      ),
    ],
  );
}
