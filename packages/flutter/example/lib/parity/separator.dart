import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => SizedBox(
  width: 320,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

const _vertical = RefractionSeparator(
  orientation: RefractionSeparatorOrientation.vertical,
);

final Map<String, WidgetBuilder> examples = {
  'plain': (_) => _column(const [
    Text('Account settings'),
    RefractionSeparator(),
    Text('Notification settings'),
    RefractionSeparator(tone: RefractionSeparatorTone.subtle),
    Text('Privacy settings'),
  ]),
  'labeled': (_) => _column(const [
    RefractionSeparator(label: Text('or')),
    RefractionSeparator(
      label: Text('Today'),
      tone: RefractionSeparatorTone.subtle,
    ),
    RefractionSeparator(label: Text('Continue with your work email address')),
    RefractionSeparator(
      label: Text(
        'A very long label that does not fit on a single line of the column and so wraps',
      ),
    ),
  ]),
  'vertical': (_) => _column(const [
    SizedBox(
      height: 40,
      child: Row(
        spacing: 12,
        children: [
          Text('Home'),
          _vertical,
          Text('Library'),
          RefractionSeparator(
            orientation: RefractionSeparatorOrientation.vertical,
            tone: RefractionSeparatorTone.subtle,
          ),
          Text('Profile'),
        ],
      ),
    ),
    Row(spacing: 12, children: [Text('Draft'), _vertical, Text('Saved today')]),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [
      RefractionSeparator(label: Text('or')),
      SizedBox(
        height: 24,
        child: Row(
          spacing: 12,
          children: [Text('First'), _vertical, Text('Second')],
        ),
      ),
      RefractionSeparator(),
    ]),
  ),
};
