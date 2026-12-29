import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 12,
  children: children,
);

final Map<String, WidgetBuilder> examples = {
  'statuses': (context) => _column([
    for (final s in RefractionPresenceStatus.values)
      RefractionPresenceIndicator(status: s, showLabel: true),
  ]),
  'dots': (context) => _column([
    for (final s in RefractionPresenceStatus.values)
      RefractionPresenceIndicator(status: s),
  ]),
  'sizes': (context) => _column([
    for (final size in RefractionPresenceSize.values)
      RefractionPresenceIndicator(
        status: RefractionPresenceStatus.online,
        size: size,
        showLabel: true,
      ),
  ]),
  'custom': (context) => SizedBox(
    width: 200,
    child: _column(const [
      RefractionPresenceIndicator(
        status: RefractionPresenceStatus.away,
        showLabel: true,
        label: 'In a meeting',
      ),
      RefractionPresenceIndicator(
        status: RefractionPresenceStatus.busy,
        showLabel: true,
        label: 'Out until Monday, writing the notes on the analytical engine',
      ),
    ]),
  ),
  'rtl': (context) => SizedBox(
    width: double.infinity,
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: _column(const [
        RefractionPresenceIndicator(
          status: RefractionPresenceStatus.online,
          showLabel: true,
        ),
        RefractionPresenceIndicator(
          status: RefractionPresenceStatus.dnd,
          showLabel: true,
        ),
      ]),
    ),
  ),
};
