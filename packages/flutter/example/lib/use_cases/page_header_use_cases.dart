import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'With actions', type: RefractionPageHeader)
Widget defaultPageHeader(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: RefractionPageHeader(
      kicker: const Text('WORKSPACE'),
      title: const Text('Members'),
      description: const Text('Everyone who can open this workspace.'),
      actions: [
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          size: RefractionButtonSize.sm,
          onPressed: () {},
          child: const Text('Export'),
        ),
        RefractionButton(
          size: RefractionButtonSize.sm,
          onPressed: () {},
          child: const Text('Invite'),
        ),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Narrow', type: RefractionPageHeader)
Widget narrowPageHeader(BuildContext context) =>
    SizedBox(width: 320, child: defaultPageHeader(context));
