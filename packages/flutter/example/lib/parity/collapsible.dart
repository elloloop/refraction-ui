import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _section(
  String title,
  String text, {
  bool open = false,
  bool disabled = false,
}) => RefractionCollapsible(
  defaultOpen: open,
  disabled: disabled,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RefractionCollapsibleTrigger(child: Text(title)),
      RefractionCollapsibleContent(child: Text(text)),
    ],
  ),
);

const _long =
    'Leave the parcel with a neighbour when nobody is in. The one at number twelve works from home, and the one across the landing is in after four.';

final Map<String, WidgetBuilder> examples = {
  'closed': (_) =>
      _section('Delivery instructions', 'Leave it with a neighbour.'),
  'open': (_) =>
      _section('Shipping address', '221 Harbour Street, flat 4', open: true),
  'disabled': (_) => _section(
    'Shipping address',
    '221 Harbour Street, flat 4',
    open: true,
    disabled: true,
  ),
  'long': (_) => _section(
    'Delivery instructions for the driver who brings the larger parcels in winter',
    _long,
    open: true,
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: _section(
        'Shipping address',
        '221 Harbour Street, flat 4',
        open: true,
      ),
    ),
  ),
};
