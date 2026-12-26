import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _some(List<Widget> buttons) => SizedBox(
  width: 460,
  child: Wrap(
    spacing: 12,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: buttons,
  ),
);

@widgetbook.UseCase(name: 'Variants', type: RefractionButton)
Widget buttonVariants(BuildContext context) => _some([
  for (final (variant, label) in const [
    (RefractionButtonVariant.primary, 'Publish'),
    (RefractionButtonVariant.secondary, 'Preview'),
    (RefractionButtonVariant.outline, 'Save a draft'),
    (RefractionButtonVariant.ghost, 'Cancel'),
    (RefractionButtonVariant.destructive, 'Delete'),
    (RefractionButtonVariant.link, 'Read the guide'),
  ])
    RefractionButton(variant: variant, onPressed: () {}, child: Text(label)),
  const RefractionButton(onPressed: null, child: Text('Not yet')),
]);

@widgetbook.UseCase(name: 'Sizes', type: RefractionButton)
Widget buttonSizes(BuildContext context) => _some([
  for (final (size, label) in const [
    (RefractionButtonSize.xs, 'Extra small'),
    (RefractionButtonSize.sm, 'Small'),
    (RefractionButtonSize.defaultSize, 'Default'),
    (RefractionButtonSize.lg, 'Large'),
  ])
    RefractionButton(size: size, onPressed: () {}, child: Text(label)),
  for (final (size, label) in const [
    (RefractionButtonSize.iconXs, 'Add a line'),
    (RefractionButtonSize.iconSm, 'Add a row'),
    (RefractionButtonSize.icon, 'Add a page'),
  ])
    RefractionButton(
      size: size,
      variant: RefractionButtonVariant.outline,
      semanticLabel: label,
      touchTarget: true,
      onPressed: () {},
      child: const Icon(Icons.add),
    ),
]);

@widgetbook.UseCase(name: 'Loading', type: RefractionButton)
Widget loadingButton(BuildContext context) => _some([
  RefractionButton(
    isLoading: true,
    onPressed: () {},
    child: const Text('Save changes'),
  ),
  RefractionButton(
    isLoading: true,
    loadingLabel: 'Saving…',
    onPressed: () {},
    child: const Text('Save changes'),
  ),
  RefractionButton(
    size: RefractionButtonSize.icon,
    variant: RefractionButtonVariant.outline,
    semanticLabel: 'Refresh',
    isLoading: true,
    onPressed: () {},
    child: const Icon(Icons.refresh),
  ),
]);

/// Ctrl+S and Alt+N press them, Command+S on a Mac. Holding Alt shows the keys.
@widgetbook.UseCase(name: 'With keys', type: RefractionButton)
Widget buttonsWithKeys(BuildContext context) => RefractionShortcutProvider(
  child: _some([
    RefractionButton(
      action: RefractionShortcutAction.save,
      onPressed: () {},
      child: const Text('Save changes'),
    ),
    RefractionButton(
      variant: RefractionButtonVariant.outline,
      shortcut: 'Alt+N',
      onPressed: () {},
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [Icon(Icons.add), Text('New page')],
      ),
    ),
  ]),
);
