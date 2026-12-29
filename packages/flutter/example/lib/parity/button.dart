import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

Widget _row(List<Widget> buttons) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: buttons,
);

const _looks = [
  (RefractionButtonVariant.primary, 'Publish'),
  (RefractionButtonVariant.secondary, 'Preview'),
  (RefractionButtonVariant.outline, 'Save a draft'),
  (RefractionButtonVariant.soft, 'Invite'),
  (RefractionButtonVariant.tertiary, 'Explore'),
  (RefractionButtonVariant.ghost, 'Cancel'),
  (RefractionButtonVariant.destructive, 'Delete'),
  (RefractionButtonVariant.link, 'Read the guide'),
];

void _nothing() {}

class _WithPlus extends StatelessWidget {
  const _WithPlus(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [const PlusIcon(), Text(label)],
  );
}

final Map<String, WidgetBuilder> examples = {
  'variants': (_) => _row([
    for (final (variant, label) in _looks)
      RefractionButton(
        variant: variant,
        onPressed: _nothing,
        child: Text(label),
      ),
  ]),
  'sizes': (_) => _row([
    for (final (size, label) in const [
      (RefractionButtonSize.xs, 'Extra small'),
      (RefractionButtonSize.sm, 'Small'),
      (RefractionButtonSize.defaultSize, 'Default'),
      (RefractionButtonSize.lg, 'Large'),
    ])
      RefractionButton(size: size, onPressed: _nothing, child: Text(label)),
    for (final (size, label) in const [
      (RefractionButtonSize.iconXs, 'Add a line'),
      (RefractionButtonSize.iconSm, 'Add a row'),
      (RefractionButtonSize.icon, 'Add a page'),
    ])
      RefractionButton(
        size: size,
        variant: RefractionButtonVariant.outline,
        semanticLabel: label,
        onPressed: _nothing,
        child: const PlusIcon(),
      ),
  ]),
  'loading': (_) => _row([
    const RefractionButton(
      isLoading: true,
      onPressed: _nothing,
      child: Text('Save changes'),
    ),
    const RefractionButton(
      isLoading: true,
      loadingLabel: 'Saving…',
      variant: RefractionButtonVariant.outline,
      onPressed: _nothing,
      child: Text('Save changes'),
    ),
  ]),
  'disabled': (_) => _row([
    for (final (variant, label) in _looks)
      RefractionButton(variant: variant, onPressed: null, child: Text(label)),
  ]),
  'icons': (_) => _row([
    const RefractionButton(onPressed: _nothing, child: _WithPlus('New page')),
    const RefractionButton(
      variant: RefractionButtonVariant.outline,
      size: RefractionButtonSize.sm,
      onPressed: _nothing,
      child: _WithPlus('Add a row'),
    ),
  ]),
  'long': (_) => const SizedBox(
    width: 240,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        RefractionButton(
          onPressed: _nothing,
          child: Text('Move the documents and ask everyone to confirm'),
        ),
        RefractionButton(
          variant: RefractionButtonVariant.outline,
          isLoading: true,
          loadingLabel: 'Moving the documents and asking everyone…',
          onPressed: _nothing,
          child: Text('Move'),
        ),
      ],
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _row(const [
      RefractionButton(onPressed: _nothing, child: _WithPlus('New page')),
      RefractionButton(
        variant: RefractionButtonVariant.outline,
        isLoading: true,
        loadingLabel: 'Saving…',
        onPressed: _nothing,
        child: Text('Save changes'),
      ),
    ]),
  ),
};
