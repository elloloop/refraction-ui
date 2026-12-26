import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Shapes and captions', type: RefractionMediaFrame)
Widget defaultMediaFrame(BuildContext context) {
  final colors = context.refractionColors;
  return Center(
    child: Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: 192,
          child: RefractionMediaFrame(
            aspectRatio: 16 / 9,
            label: const Text('16:9 · PNG'),
            child: ColoredBox(color: colors.primarySoft),
          ),
        ),
        const SizedBox(
          width: 108,
          child: RefractionMediaFrame(
            label: Text('0:42'),
            labelAlignment: AlignmentDirectional.bottomEnd,
          ),
        ),
        const SizedBox(
          width: 80,
          child: RefractionMediaFrame(
            aspectRatio: 3 / 4,
            tone: RefractionMediaFrameTone.tertiary,
            label: Text('3:4'),
          ),
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Tones, empty', type: RefractionMediaFrame)
Widget toneMediaFrame(BuildContext context) {
  return Center(
    child: Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final tone in RefractionMediaFrameTone.values)
          SizedBox(
            width: 224,
            child: RefractionMediaFrame(
              aspectRatio: 16 / 9,
              tone: tone,
              label: const Text('Rendering…'),
            ),
          ),
      ],
    ),
  );
}
