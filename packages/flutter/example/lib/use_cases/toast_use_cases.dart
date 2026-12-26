import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: RefractionToast)
Widget defaultToast(BuildContext context) {
  return Center(
    child: RefractionButton(
      onPressed: () {
        RefractionToast.show(context: context, title: 'Message Sent');
      },
      child: const Text('Show Default Toast'),
    ),
  );
}

@widgetbook.UseCase(name: 'With Description', type: RefractionToast)
Widget descriptionToast(BuildContext context) {
  return Center(
    child: RefractionButton(
      onPressed: () {
        RefractionToast.show(
          context: context,
          title: 'Account updated',
          description: 'Your profile information has been saved successfully.',
        );
      },
      child: const Text('Show Description Toast'),
    ),
  );
}

@widgetbook.UseCase(name: 'Variants', type: RefractionToast)
Widget toastVariants(BuildContext context) {
  return Center(
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final variant in RefractionToastVariant.values)
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () {
              RefractionToast.show(
                context: context,
                variant: variant,
                description: switch (variant) {
                  RefractionToastVariant.standard => 'Copied to the clipboard.',
                  RefractionToastVariant.success => 'Your changes are live.',
                  RefractionToastVariant.warning => '1.2 GB are left.',
                  RefractionToastVariant.error => 'Your device is offline.',
                },
              );
            },
            child: Text(variant.name),
          ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Stays until dismissed', type: RefractionToast)
Widget stayingToast(BuildContext context) {
  RefractionToastHandle? shown;
  return Center(
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        RefractionButton(
          onPressed: () {
            shown?.dismiss();
            shown = RefractionToast.show(
              context: context,
              variant: RefractionToastVariant.error,
              title: 'Not saved',
              description: 'Your device is offline.',
              actionLabel: 'Retry',
              onAction: () {},
              duration: Duration.zero,
            );
          },
          child: const Text('Go offline'),
        ),
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          onPressed: () => shown?.dismiss(),
          child: const Text('Come back online'),
        ),
      ],
    ),
  );
}
