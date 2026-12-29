import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionSlider)
Widget defaultSlider(BuildContext context) {
  return const SizedBox(
    width: 300,
    child: RefractionSlider(value: 50),
  );
}

@widgetbook.UseCase(name: 'Custom Colors', type: RefractionSlider)
Widget customColorsSlider(BuildContext context) {
  return const SizedBox(
    width: 300,
    child: RefractionSlider(
      value: 70,
      style: RefractionSliderStyle(
        activeTrackColor: Colors.green,
        inactiveTrackColor: Colors.red,
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'Disabled', type: RefractionSlider)
Widget disabledSlider(BuildContext context) {
  return const SizedBox(
    width: 300,
    child: RefractionSlider(
      value: 30,
      // Leaving onChanged null disables it
    ),
  );
}

@widgetbook.UseCase(name: 'Steps', type: RefractionSlider)
Widget steppedSlider(BuildContext context) {
  return SizedBox(
    width: 300,
    child: RefractionSlider(
      semanticLabel: 'Temperature',
      semanticFormatterCallback: (value) => '$value degrees',
      initialValue: 18.5,
      min: 10,
      max: 28,
      step: 0.5,
    ),
  );
}
