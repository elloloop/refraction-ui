import 'package:flutter/material.dart';

import '../internal/palette.dart';
import '../theme/refraction_component_style.dart';
import 'dropdown_menu.dart';

/// One command of a palette.
class RefractionCommandItem {
  /// What it does; also what a search is compared with.
  final String label;

  /// Before the label.
  final Widget icon;

  /// The keys that do the same, as text.
  final String? shortcut;

  /// Called when it is chosen.
  final VoidCallback onSelected;

  /// Creates a command.
  const RefractionCommandItem({
    required this.label,
    required this.icon,
    this.shortcut,
    required this.onSelected,
  });
}

/// A heading and its commands.
class RefractionCommandGroup {
  /// The heading, shown as it is written.
  final String heading;

  /// The commands under it.
  final List<RefractionCommandItem> items;

  /// Creates a group.
  const RefractionCommandGroup({required this.heading, required this.items});
}

/// What the palettes add to the look of a menu: the search field, and for
/// `RefractionCommandDialog` its size, status, second lines and filter chips.
///
/// The surface and the rows are those of every menu, in [RefractionMenuStyle].
/// What a field leaves out comes from the theme's tokens.
class RefractionCommandStyle
    extends RefractionComponentStyle<RefractionCommandStyle> {
  /// The least height of the search field.
  final double? fieldHeight;

  /// The text of the search field, on top of that of a row.
  final TextStyle? fieldTextStyle;

  /// The hint in the search field.
  final Color? placeholderColor;

  /// The most that the dialog is wide.
  final double? dialogWidth;

  /// The most that the dialog is high.
  final double? dialogHeight;

  /// The room above the dialog. Its top stays put while the results change.
  final double? dialogTop;

  /// "Searching…" in the dialog, on top of the theme's caption text.
  final TextStyle? statusStyle;

  /// The second line of a result, on top of the theme's caption text. In the
  /// highlighted row it has the color of the row.
  final TextStyle? descriptionStyle;

  /// The height of a filter chip.
  final double? chipHeight;

  /// The room in a chip.
  final EdgeInsets? chipPadding;

  /// The room between chips.
  final double? chipGap;

  /// The corners of a chip.
  final BorderRadius? chipBorderRadius;

  /// The width of a chip's outline.
  final double? chipBorderWidth;

  /// The text of a chip, on top of the theme's caption text.
  final TextStyle? chipTextStyle;

  /// A chip.
  final Color? chipBackground;

  /// Its text.
  final Color? chipForeground;

  /// Its outline.
  final Color? chipBorderColor;

  /// A chip under the pointer.
  final Color? chipHoverBackground;

  /// Its text.
  final Color? chipHoverForeground;

  /// The chosen chip and its outline.
  final Color? chipSelectedBackground;

  /// Its text and check mark.
  final Color? chipSelectedForeground;

  /// The focus ring of a chip.
  final Color? chipRingColor;

  /// Creates a style. Everything is optional.
  const RefractionCommandStyle({
    this.fieldHeight,
    this.fieldTextStyle,
    this.placeholderColor,
    this.dialogWidth,
    this.dialogHeight,
    this.dialogTop,
    this.statusStyle,
    this.descriptionStyle,
    this.chipHeight,
    this.chipPadding,
    this.chipGap,
    this.chipBorderRadius,
    this.chipBorderWidth,
    this.chipTextStyle,
    this.chipBackground,
    this.chipForeground,
    this.chipBorderColor,
    this.chipHoverBackground,
    this.chipHoverForeground,
    this.chipSelectedBackground,
    this.chipSelectedForeground,
    this.chipRingColor,
  });

  @override
  RefractionCommandStyle merge(RefractionCommandStyle? other) {
    if (other == null) return this;
    return RefractionCommandStyle(
      fieldHeight: fieldHeight ?? other.fieldHeight,
      fieldTextStyle:
          other.fieldTextStyle?.merge(fieldTextStyle) ?? fieldTextStyle,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      dialogWidth: dialogWidth ?? other.dialogWidth,
      dialogHeight: dialogHeight ?? other.dialogHeight,
      dialogTop: dialogTop ?? other.dialogTop,
      statusStyle: other.statusStyle?.merge(statusStyle) ?? statusStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      chipHeight: chipHeight ?? other.chipHeight,
      chipPadding: chipPadding ?? other.chipPadding,
      chipGap: chipGap ?? other.chipGap,
      chipBorderRadius: chipBorderRadius ?? other.chipBorderRadius,
      chipBorderWidth: chipBorderWidth ?? other.chipBorderWidth,
      chipTextStyle: other.chipTextStyle?.merge(chipTextStyle) ?? chipTextStyle,
      chipBackground: chipBackground ?? other.chipBackground,
      chipForeground: chipForeground ?? other.chipForeground,
      chipBorderColor: chipBorderColor ?? other.chipBorderColor,
      chipHoverBackground: chipHoverBackground ?? other.chipHoverBackground,
      chipHoverForeground: chipHoverForeground ?? other.chipHoverForeground,
      chipSelectedBackground:
          chipSelectedBackground ?? other.chipSelectedBackground,
      chipSelectedForeground:
          chipSelectedForeground ?? other.chipSelectedForeground,
      chipRingColor: chipRingColor ?? other.chipRingColor,
    );
  }
}

/// A search field over a list of commands, for a place in a page.
///
/// Typing narrows the commands to those whose label contains the text. The
/// arrows move the highlight, from one end to the other as well, and Enter
/// chooses.
///
/// See also:
///
///  * `RefractionCommandMenu`, which takes the focus and lies above the page.
class RefractionCommand extends StatelessWidget {
  /// The hint in the search field.
  final String placeholder;

  /// The commands.
  final List<RefractionCommandGroup> groups;

  /// The most it is high before its list scrolls.
  final double maxHeight;

  /// The look of the search field, before the theme's own.
  final RefractionCommandStyle? style;

  /// The look of the surface and the rows, before the theme's own menu style.
  final RefractionMenuStyle? menuStyle;

  /// Creates a palette.
  const RefractionCommand({
    super.key,
    this.placeholder = 'Type a command or search...',
    required this.groups,
    this.maxHeight = 400.0,
    this.style,
    this.menuStyle,
  });

  @override
  Widget build(BuildContext context) => CommandPalette(
    groups: groups,
    placeholder: placeholder,
    maxHeight: maxHeight,
    style: style,
    menuStyle: menuStyle,
    wraps: true,
    takesFocus: false,
    lifted: false,
  );
}
