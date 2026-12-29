import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _example(
  String trigger,
  String message, {
  RefractionPlacement placement = RefractionPlacement.top,
  bool disabled = false,
}) => RefractionTooltip(
  message: Text(message),
  placement: placement,
  child: RefractionButton(
    variant: RefractionButtonVariant.outline,
    onPressed: disabled ? null : () {},
    child: Text(trigger),
  ),
);

final Map<String, WidgetBuilder> examples = {
  'top': (context) => Padding(
    padding: const EdgeInsets.only(top: 80, left: 120),
    child: _example('Copy', 'Copy to clipboard'),
  ),
  'sides': (context) => Padding(
    padding: const EdgeInsets.only(top: 40, left: 120),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 64,
      children: [
        _example(
          'Right',
          'Shown on the right',
          placement: RefractionPlacement.right,
        ),
        _example(
          'Bottom',
          'Shown below',
          placement: RefractionPlacement.bottom,
        ),
        _example('Left', 'On the left', placement: RefractionPlacement.left),
      ],
    ),
  ),
  'edge': (context) =>
      _example('At the edge', 'There is no room above, so it goes below'),
  'long': (context) => Padding(
    padding: const EdgeInsets.only(top: 120, left: 40),
    child: _example(
      'Why is this locked?',
      'Ada Lovelace locked this document on Monday. Only the person who locked it, or somebody who looks after the workspace, can unlock it again.',
    ),
  ),
  'disabled': (context) => Padding(
    padding: const EdgeInsets.only(top: 80, left: 120),
    child: _example('Publish', 'Add a title first', disabled: true),
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: Padding(
        padding: const EdgeInsets.only(top: 80, right: 120),
        child: _example('Delete', 'Removes it for everyone'),
      ),
    ),
  ),
};
