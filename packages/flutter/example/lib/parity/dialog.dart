import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _example(
  BuildContext context, {
  required String trigger,
  required String title,
  required String description,
  required String main,
  bool destructive = false,
  Widget? content,
}) => RefractionButton(
  variant: RefractionButtonVariant.outline,
  onPressed: () => RefractionDialog.show<void>(
    context: context,
    title: Text(title),
    description: Text(description),
    content: content,
    actions: [
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      RefractionButton(
        variant: destructive
            ? RefractionButtonVariant.destructive
            : RefractionButtonVariant.primary,
        onPressed: () => Navigator.of(context).pop(),
        child: Text(main),
      ),
    ],
  ),
  child: Text(trigger),
);

final Map<String, WidgetBuilder> examples = {
  'confirm': (context) => _example(
    context,
    trigger: 'Delete project',
    title: 'Delete this project?',
    description:
        'Its 12 files and all of their comments are removed for everyone. This cannot be undone.',
    main: 'Delete it',
    destructive: true,
  ),
  'form': (context) => _example(
    context,
    trigger: 'Edit profile',
    title: 'Edit profile',
    description: 'Everyone in the workspace can see this.',
    main: 'Save changes',
    content: const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        RefractionInput(placeholder: 'Display name'),
        RefractionInput(placeholder: 'ada@example.com'),
      ],
    ),
  ),
  'long': (context) => _example(
    context,
    trigger: 'Move documents',
    title:
        'Move the quarterly planning documents and everything linked from them to another workspace?',
    description:
        'People who can open them today keep their access until the end of the month. After that they need to be added by hand, one by one, by somebody who looks after the new workspace.',
    main: 'Move documents and ask people to confirm',
  ),
};
