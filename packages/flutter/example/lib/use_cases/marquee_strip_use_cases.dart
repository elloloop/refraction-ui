import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default Static', type: RefractionMarqueeStrip)
Widget marqueeStripDefaultUseCase(BuildContext context) {
  return const RefractionMarqueeStrip(
    label: 'Poured at',
    items: [
      'Harbour Kitchen',
      'Café Lumen',
      'The Long Table',
      'Nine Elms Bakery',
    ],
  );
}

@widgetbook.UseCase(name: 'Continuous Scroll', type: RefractionMarqueeStrip)
Widget marqueeStripScrollUseCase(BuildContext context) {
  return const RefractionMarqueeStrip(
    scroll: true,
    items: ['Lisbon', 'Madrid', 'Barcelona', 'Lyon', 'Geneva', 'Milan'],
  );
}

@widgetbook.UseCase(name: 'Once round in 20 s', type: RefractionMarqueeStrip)
Widget marqueeStripPacedUseCase(BuildContext context) {
  return const RefractionMarqueeStrip(
    scroll: true,
    items: ['Lisbon', 'Madrid', 'Barcelona', 'Lyon', 'Geneva', 'Milan'],
    style: RefractionMarqueeStripStyle(duration: Duration(seconds: 20)),
  );
}
