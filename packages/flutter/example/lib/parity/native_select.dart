import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _roles = [
  DropdownMenuItem(value: 'viewer', child: Text('Viewer')),
  DropdownMenuItem(value: 'commenter', child: Text('Commenter')),
  DropdownMenuItem(value: 'editor', child: Text('Editor')),
  DropdownMenuItem(value: 'owner', enabled: false, child: Text('Owner')),
  DropdownMenuItem(
    value: 'long',
    child: Text(
      'Guest who may only read the parts shared with them by name',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  ),
];

void _nothing(String? value) {}

Widget _role(
  String label, {
  String? chosen,
  bool invalid = false,
  bool disabled = false,
  RefractionSelectSize? size,
}) => RefractionSelect<String>(
  items: _roles,
  semanticLabel: label,
  placeholder: 'Choose a role',
  initialValue: chosen,
  invalid: invalid,
  disabled: disabled,
  size: size,
  onChanged: _nothing,
);

Widget _column(List<Widget> children) =>
    SizedBox(width: 240, child: Column(spacing: 16, children: children));

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    _role('Role'),
    _role('Reviewer', chosen: 'editor'),
    _role('Invalid', invalid: true),
    _role('Disabled', chosen: 'editor', disabled: true),
    _role('Long', chosen: 'long'),
  ]),
  'sizes': (_) => _column([
    _role('Small', chosen: 'viewer', size: RefractionSelectSize.sm),
    _role('Default', chosen: 'viewer'),
    _role('Large', chosen: 'viewer', size: RefractionSelectSize.lg),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([_role('Role'), _role('Reviewer', chosen: 'editor')]),
  ),
};
