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
        query: 'creme',
        style: style,
      ),
      RefractionHighlightText(
        'The cat sat beside the concatenation',
        query: 'cat',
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

@widgetbook.UseCase(name: 'Over two lines', type: RefractionHighlightText)
Widget wrappedHighlightText(BuildContext context) {
  final style = context.refractionTheme.textStyle.copyWith(fontSize: 16);
  return SizedBox(
    width: 260,
    child: RefractionHighlightText(
      'A phrase of several words is marked as one, on every line it is on.',
      query: 'several words is marked as one, on every',
      style: style,
    ),
  );
}

@widgetbook.UseCase(name: 'Branded', type: RefractionHighlightText)
Widget brandedHighlightText(BuildContext context) {
  final colors = context.refractionColors;
  return RefractionHighlightText(
    'A quieter tint for Crème brûlée',
    query: 'creme brulee',
    style: context.refractionTheme.textStyle.copyWith(fontSize: 16),
    look: RefractionHighlightTextStyle(
      background: colors.primary.withValues(alpha: 0.12),
      markStyle: TextStyle(color: colors.foreground),
      borderRadius: const BorderRadius.all(Radius.circular(6)),
      spread: 3,
    ),
  );
}
