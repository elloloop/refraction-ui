import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _roles = [
  DropdownMenuItem(value: 'viewer', child: Text('Viewer')),
  DropdownMenuItem(value: 'commenter', child: Text('Commenter')),
  DropdownMenuItem(value: 'editor', child: Text('Editor')),
  DropdownMenuItem(value: 'owner', enabled: false, child: Text('Owner')),
];

@widgetbook.UseCase(name: 'Default', type: RefractionSelect)
Widget defaultSelect(BuildContext context) => const SizedBox(
  width: 240,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      RefractionField(
        label: 'Role',
        child: RefractionSelect<String>(items: _roles, initialValue: 'editor'),
      ),
      RefractionField(
        label: 'Role of a guest',
        child: RefractionSelect<String>(items: _roles, onChanged: _nothing),
      ),
    ],
  ),
);

@widgetbook.UseCase(name: 'States', type: RefractionSelect)
Widget selectStates(BuildContext context) => const SizedBox(
  width: 240,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      RefractionField(
        label: 'Reviewer',
        error: 'Choose who reads it first.',
        child: RefractionSelect<String>(items: _roles, onChanged: _nothing),
      ),
      RefractionField(
        label: 'Plan',
        child: RefractionSelect<String>(
          items: _roles,
          value: 'editor',
          disabled: true,
        ),
      ),
      RefractionField(
        label: 'Only read',
        child: RefractionSelect<String>(items: _roles, value: 'editor'),
      ),
    ],
  ),
);

void _nothing(String? value) {}
