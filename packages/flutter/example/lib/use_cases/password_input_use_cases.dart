import 'package:flutter/material.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:refraction_ui/refraction_ui.dart';

@widgetbook.UseCase(name: 'Default', type: RefractionPasswordInput)
Widget defaultPasswordField(BuildContext context) {
  return const SizedBox(
    width: 320,
    child: RefractionPasswordInput(
      placeholder: 'Password',
      leadingIcon: Icon(Icons.lock_outline),
    ),
  );
}

@widgetbook.UseCase(name: 'Validation', type: RefractionPasswordInput)
Widget validationPasswordField(BuildContext context) {
  return const SizedBox(
    width: 320,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        RefractionPasswordInput(
          placeholder: 'Valid password',
          validationState: RefractionInputValidationState.valid,
        ),
        RefractionPasswordInput(
          placeholder: 'Invalid password',
          leadingIcon: Icon(Icons.lock_outline),
          validationState: RefractionInputValidationState.invalid,
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(
  name: 'Sizes, read-only and disabled',
  type: RefractionPasswordInput,
)
Widget sizesPasswordInput(BuildContext context) {
  return const SizedBox(
    width: 320,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        RefractionPasswordInput(
          placeholder: 'Small',
          size: RefractionInputSize.sm,
        ),
        RefractionPasswordInput(placeholder: 'Default'),
        RefractionPasswordInput(
          placeholder: 'Large',
          size: RefractionInputSize.lg,
        ),
        RefractionPasswordInput(placeholder: 'Read-only', readOnly: true),
        RefractionPasswordInput(placeholder: 'Disabled', disabled: true),
      ],
    ),
  );
}
