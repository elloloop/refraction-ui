import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => ConstrainedBox(
  constraints: const BoxConstraints(maxWidth: 320),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: children,
  ),
);

List<Widget> _card({bool animate = true}) => [
  Row(
    spacing: 12,
    children: [
      RefractionSkeleton(
        shape: SkeletonShape.circular,
        width: 40,
        animate: animate,
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          RefractionSkeleton(
            shape: SkeletonShape.text,
            width: 120,
            animate: animate,
          ),
          RefractionSkeleton(
            shape: SkeletonShape.text,
            width: 200,
            animate: animate,
          ),
        ],
      ),
    ],
  ),
  RefractionSkeleton(
    shape: SkeletonShape.rounded,
    height: 120,
    animate: animate,
  ),
];

final Map<String, WidgetBuilder> examples = {
  'shapes': (_) => _column(const [
    RefractionSkeleton(shape: SkeletonShape.text),
    RefractionSkeleton(shape: SkeletonShape.text, width: 200),
    RefractionSkeleton(shape: SkeletonShape.circular, width: 48),
    RefractionSkeleton(shape: SkeletonShape.circular, height: 32),
    RefractionSkeleton(
      shape: SkeletonShape.rectangular,
      width: 320,
      height: 96,
    ),
    RefractionSkeleton(shape: SkeletonShape.rounded, width: 320, height: 80),
    RefractionSkeleton(shape: SkeletonShape.rounded, width: 120, height: 36),
  ]),
  'paragraphs': (_) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        RefractionSkeletonText(),
        RefractionSkeletonText(lines: 1),
        RefractionSkeletonText(lines: 9),
      ],
    ),
  ),
  'card': (_) => _column(_card()),
  'still': (_) => _column([
    ..._card(animate: false),
    const RefractionSkeletonText(lines: 2, animate: false),
  ]),
  'bare': (_) => _column(const [
    RefractionSkeleton(width: 200, height: 48),
    RefractionSkeleton(),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([..._card(), const RefractionSkeletonText()]),
  ),
};
