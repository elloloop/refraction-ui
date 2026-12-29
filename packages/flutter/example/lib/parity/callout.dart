import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

Widget _column(List<Widget> children) =>
    SizedBox(width: 340, child: Column(spacing: 12, children: children));

void _nothing() {}

void _calendar(Path path) => path
  ..moveTo(3, 5)
  ..lineTo(21, 5)
  ..lineTo(21, 21)
  ..lineTo(3, 21)
  ..close()
  ..moveTo(3, 10)
  ..lineTo(21, 10)
  ..moveTo(8, 3)
  ..lineTo(8, 7)
  ..moveTo(16, 3)
  ..lineTo(16, 7);

final Map<String, WidgetBuilder> examples = {
  'variants': (_) => _column(const [
    RefractionCallout(child: Text('A note about your notes.')),
    RefractionCallout(
      variant: RefractionCalloutVariant.info,
      child: Text('This feature is in beta.'),
    ),
    RefractionCallout(
      variant: RefractionCalloutVariant.success,
      child: Text('Your changes were saved.'),
    ),
    RefractionCallout(
      variant: RefractionCalloutVariant.warning,
      child: Text('This will overwrite your settings.'),
    ),
    RefractionCallout(
      variant: RefractionCalloutVariant.destructive,
      child: Text('Deleting a project cannot be undone.'),
    ),
  ]),
  'composed': (_) => _column([
    for (final variant in const [
      RefractionCalloutVariant.standard,
      RefractionCalloutVariant.info,
      RefractionCalloutVariant.success,
      RefractionCalloutVariant.warning,
      RefractionCalloutVariant.destructive,
    ])
      RefractionCallout(
        variant: variant,
        title: 'Storage',
        description: 'You have used 8 of 10 GB.',
      ),
  ]),
  'action': (_) => _column(const [
    RefractionCallout(
      variant: RefractionCalloutVariant.warning,
      title: 'Your trial ends soon',
      description: 'Choose a plan to keep your projects.',
      action: RefractionButton(
        size: RefractionButtonSize.sm,
        onPressed: _nothing,
        child: Text('Choose a plan'),
      ),
    ),
    RefractionCallout(
      variant: RefractionCalloutVariant.success,
      description: 'Archived.',
      action: RefractionButton(
        size: RefractionButtonSize.sm,
        variant: RefractionButtonVariant.outline,
        onPressed: _nothing,
        child: Text('Undo'),
      ),
    ),
  ]),
  'icons': (_) => _column(const [
    RefractionCallout(
      variant: RefractionCalloutVariant.info,
      icon: ParityIcon(_calendar),
      child: Text('The demo is on 12 March.'),
    ),
    RefractionCallout(
      icon: ParityIcon(_calendar),
      child: Text('A default callout with an icon.'),
    ),
    RefractionCallout(
      variant: RefractionCalloutVariant.warning,
      showIcon: false,
      child: Text('Warning: without an icon.'),
    ),
    RefractionCallout(
      variant: RefractionCalloutVariant.success,
      title: 'A title alone',
    ),
  ]),
  'long': (_) => _column(const [
    RefractionCallout(
      variant: RefractionCalloutVariant.info,
      title:
          'A very long title that has to go on to a second line in a narrow column',
      description:
          'The description is long too. It says what happened, why it happened and what can be done about it, over several lines of text.',
    ),
    RefractionCallout(
      variant: RefractionCalloutVariant.destructive,
      child: Text(
        'Supercalifragilisticexpialidocioussupercalifragilisticexpialidocious',
      ),
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionCallout(
        variant: RefractionCalloutVariant.info,
        title: 'Storage',
        description: 'You have used 8 of 10 GB.',
        action: RefractionButton(
          size: RefractionButtonSize.sm,
          onPressed: _nothing,
          child: Text('Upgrade'),
        ),
      ),
    ]),
  ),
};
