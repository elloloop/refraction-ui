import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionFeedbackDialog)
Widget feedbackDialog(BuildContext context) => RefractionButton(
  onPressed: () => RefractionFeedbackDialog.show(
    context: context,
    description: 'What works, and what gets in the way?',
    onSubmit: (_) => Future<void>.delayed(const Duration(seconds: 1)),
  ),
  child: const Text('Send feedback'),
);

@widgetbook.UseCase(name: 'Not sent', type: RefractionFeedbackDialog)
Widget failingFeedbackDialog(BuildContext context) => RefractionButton(
  variant: RefractionButtonVariant.outline,
  onPressed: () => RefractionFeedbackDialog.show(
    context: context,
    title: 'Report a problem',
    type: RefractionFeedbackType.video,
    onSubmit: (_) => Future<void>.delayed(
      const Duration(seconds: 1),
      () => throw StateError('Offline'),
    ),
  ),
  child: const Text('Report a problem'),
);
