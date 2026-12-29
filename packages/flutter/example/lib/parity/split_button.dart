import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}

const _items = <RefractionDropdownEntry>[
  RefractionDropdownGroup(
    label: 'Other ways',
    children: [
      RefractionDropdownItem(label: 'Save as draft', onSelected: _nothing),
      RefractionDropdownItem(label: 'Save a copy', onSelected: _nothing),
      RefractionDropdownItem(
        label: 'Save as template',
        disabled: true,
        onSelected: _nothing,
      ),
    ],
  ),
  RefractionDropdownDivider(),
  RefractionDropdownItem(
    label: 'Discard',
    destructive: true,
    onSelected: _nothing,
  ),
];

Widget _split(
  String label,
  String menu, {
  RefractionButtonVariant variant = RefractionButtonVariant.primary,
  RefractionButtonSize size = RefractionButtonSize.defaultSize,
  bool enabled = true,
  bool loading = false,
  bool actionOff = false,
  bool caretOff = false,
}) => RefractionSplitButton(
  variant: variant,
  size: size,
  enabled: enabled,
  isLoading: loading,
  menuEnabled: !caretOff,
  menuLabel: menu,
  onPressed: actionOff ? null : _nothing,
  items: _items,
  child: Text(label),
);

Widget _row(List<Widget> children) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

const _looks = [
  (RefractionButtonVariant.primary, 'Publish'),
  (RefractionButtonVariant.secondary, 'Preview'),
  (RefractionButtonVariant.outline, 'Save'),
  (RefractionButtonVariant.soft, 'Invite'),
  (RefractionButtonVariant.tertiary, 'Explore'),
  (RefractionButtonVariant.ghost, 'Share'),
  (RefractionButtonVariant.destructive, 'Delete'),
  (RefractionButtonVariant.link, 'Export'),
];

Widget _centred(List<Widget> children) => Padding(
  padding: const EdgeInsets.only(top: 16),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 12,
    children: children,
  ),
);

final Map<String, WidgetBuilder> examples = {
  'variants': (_) => _row([
    for (final (variant, label) in _looks)
      _split(label, '$label options', variant: variant),
  ]),
  'sizes': (_) => _row([
    _split('Small', 'Small options', size: RefractionButtonSize.sm),
    _split('Default', 'Default options'),
    _split('Large', 'Large options', size: RefractionButtonSize.lg),
  ]),
  'disabled': (_) => _row([
    _split('All off', 'All off options', enabled: false),
    _split(
      'All off',
      'Outline off options',
      enabled: false,
      variant: RefractionButtonVariant.outline,
    ),
    _split('Action off', 'Action off options', actionOff: true),
    _split('Caret off', 'Caret off options', caretOff: true),
  ]),
  'loading': (_) => _row([
    _split('Save changes', 'Save options', loading: true),
    _split(
      'Publish',
      'Publish options',
      loading: true,
      variant: RefractionButtonVariant.outline,
    ),
  ]),
  'long': (_) => SizedBox(
    width: 240,
    child: _split('Save and publish to every reader of the newsletter', 'More'),
  ),
  'menu': (_) => _centred([
    _split('Save', 'Save options', variant: RefractionButtonVariant.outline),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _centred([
      _split('Save', 'Save options', variant: RefractionButtonVariant.outline),
      _split('Publish', 'Publish options'),
    ]),
  ),
};
