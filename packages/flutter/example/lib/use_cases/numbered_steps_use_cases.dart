import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionNumberedSteps)
Widget numberedStepsDefaultUseCase(BuildContext context) {
  return const RefractionNumberedSteps(
    items: [
      RefractionNumberedStepItem(
        title: Text('Sign Up'),
        body: Text('Create a free developer account in seconds.'),
      ),
      RefractionNumberedStepItem(
        title: Text('Install Package'),
        body: Text('Add the Refraction UI adapter to your dependencies.'),
      ),
      RefractionNumberedStepItem(
        title: Text('Build Interfaces'),
        body: Text('Compose theme-driven layouts that work everywhere.'),
      ),
    ],
  );
}

const _four = [
  RefractionNumberedStepItem(
    title: Text('Pick a course'),
    body: Text('Choose what you want to learn first.'),
  ),
  RefractionNumberedStepItem(
    title: Text('Set a time'),
    body: Text('Ten minutes a day are enough.'),
  ),
  RefractionNumberedStepItem(
    title: Text('Learn'),
    body: Text('Do the lesson when we remind you.'),
  ),
  RefractionNumberedStepItem(
    title: Text('Repeat'),
    body: Text('Old words come back before you forget them.'),
  ),
];

@widgetbook.UseCase(name: 'Four in little room', type: RefractionNumberedSteps)
Widget numberedStepsNarrowUseCase(BuildContext context) => const SizedBox(
  width: 640,
  child: RefractionNumberedSteps(items: _four, headingLevel: 3),
);

@widgetbook.UseCase(name: 'Branded', type: RefractionNumberedSteps)
Widget numberedStepsBrandedUseCase(BuildContext context) {
  final colors = context.refractionColors;
  return RefractionNumberedSteps(
    items: _four,
    style: RefractionNumberedStepsStyle(
      background: colors.muted,
      borderWidth: 0,
      borderRadius: BorderRadius.zero,
      gap: 2,
      ordinalColor: colors.foreground,
      ordinalStyle: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300),
      bodyColor: colors.foreground,
    ),
  );
}
