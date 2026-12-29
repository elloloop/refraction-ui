import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) =>
    SizedBox(width: 340, child: Column(spacing: 12, children: children));

void _nothing() {}

const _variants = [
  RefractionAlertVariant.standard,
  RefractionAlertVariant.destructive,
  RefractionAlertVariant.warning,
  RefractionAlertVariant.success,
  RefractionAlertVariant.info,
];

final Map<String, WidgetBuilder> examples = {
  'variants': (_) => _column([
    for (final variant in _variants)
      RefractionAlert(
        variant: variant,
        title: 'Sync status',
        description: 'Your files were checked a minute ago.',
      ),
  ]),
  'titles': (_) => _column([
    for (final variant in _variants)
      RefractionAlert(variant: variant, title: 'Sync status'),
  ]),
  'action': (_) => _column(const [
    RefractionAlert(
      variant: RefractionAlertVariant.destructive,
      title: 'Could not save changes',
      description: 'Check your network connection and try again.',
      action: RefractionButton(
        size: RefractionButtonSize.sm,
        variant: RefractionButtonVariant.outline,
        onPressed: _nothing,
        child: Text('Retry'),
      ),
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionAlert(
        variant: RefractionAlertVariant.warning,
        title: 'Storage',
        description: 'You have used 8 of 10 GB.',
      ),
    ]),
  ),
};
