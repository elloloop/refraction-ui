import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

void _search(Path path) => path
  ..addOval(Rect.fromCircle(center: const Offset(11, 11), radius: 7))
  ..moveTo(20, 20)
  ..lineTo(16, 16);

void _trash(Path path) => path
  ..moveTo(4, 7)
  ..lineTo(20, 7)
  ..moveTo(9, 7)
  ..lineTo(9, 4)
  ..lineTo(15, 4)
  ..lineTo(15, 7)
  ..moveTo(6, 7)
  ..lineTo(7, 20)
  ..lineTo(17, 20)
  ..lineTo(18, 7);

void _bold(Path path) => path
  ..moveTo(7, 5)
  ..lineTo(13, 5)
  ..arcToPoint(const Offset(13, 12), radius: const Radius.circular(3.5))
  ..lineTo(7, 12)
  ..close()
  ..moveTo(7, 12)
  ..lineTo(14, 12)
  ..arcToPoint(const Offset(14, 19), radius: const Radius.circular(3.5))
  ..lineTo(7, 19)
  ..close();

const _searchIcon = ParityIcon(_search);
const _trashIcon = ParityIcon(_trash);
const _boldIcon = ParityIcon(_bold);

void _nothing() {}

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
  (RefractionButtonVariant.ghost, 'Close'),
  (RefractionButtonVariant.destructive, 'Delete'),
  (RefractionButtonVariant.link, 'Open'),
];

Widget _outline(
  Widget icon,
  String label, {
  RefractionIconButtonSize size = RefractionIconButtonSize.md,
  double? iconSize,
  String? shortcutHint,
}) => RefractionIconButton(
  variant: RefractionButtonVariant.outline,
  size: size,
  iconSize: iconSize,
  shortcutHint: shortcutHint,
  icon: icon,
  label: label,
  onPressed: _nothing,
);

Widget _tips(List<Widget> children) => Padding(
  padding: const EdgeInsets.only(left: 96, right: 96, top: 64),
  child: Row(spacing: 12, children: children),
);

final Map<String, WidgetBuilder> examples = {
  'variants': (_) => _row([
    for (final (variant, label) in _looks)
      RefractionIconButton(
        variant: variant,
        icon: _searchIcon,
        label: label,
        onPressed: _nothing,
      ),
  ]),
  'sizes': (_) => _row([
    _outline(_trashIcon, 'Extra small', size: RefractionIconButtonSize.xs),
    _outline(_trashIcon, 'Small', size: RefractionIconButtonSize.sm),
    _outline(_trashIcon, 'Default'),
    _outline(_trashIcon, 'Large icon', iconSize: 24),
  ]),
  'toggle': (_) => _row([
    const RefractionIconButton(
      icon: _boldIcon,
      label: 'Bold',
      pressed: true,
      onPressed: _nothing,
    ),
    const RefractionIconButton(
      icon: _boldIcon,
      label: 'Italic',
      pressed: false,
      onPressed: _nothing,
    ),
    const RefractionIconButton(
      variant: RefractionButtonVariant.outline,
      icon: _boldIcon,
      label: 'Underline',
      pressed: true,
      onPressed: _nothing,
    ),
  ]),
  'disabled': (_) => _row([
    for (final (variant, label) in _looks)
      RefractionIconButton(
        variant: variant,
        icon: _searchIcon,
        label: label,
        onPressed: null,
      ),
    const RefractionIconButton(
      icon: _boldIcon,
      label: 'Bold',
      pressed: true,
      onPressed: null,
    ),
  ]),
  'tooltips': (_) => _tips([
    _outline(_searchIcon, 'Search messages', shortcutHint: 'Ctrl+K'),
    _outline(
      _trashIcon,
      'Delete this conversation and everything that was attached to it',
    ),
  ]),
  'top': (_) => _row([_outline(_searchIcon, 'Search every message')]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _tips([
      _outline(_searchIcon, 'Search messages', shortcutHint: 'Ctrl+K'),
      _outline(_trashIcon, 'Delete'),
    ]),
  ),
};
