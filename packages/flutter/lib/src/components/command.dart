import 'package:flutter/material.dart';

import '../internal/palette.dart';
import '../theme/refraction_component_style.dart';
import 'dropdown_menu.dart';

/// One command of a palette.
class RefractionCommandItem {
  /// What it does.
  final String label;

  /// What a search is compared with. By default it is the [label]; give words
  /// that somebody may look for as well.
  final String? value;

  /// Before the label.
  final Widget? icon;

  /// The keys that do the same, as text.
  final String? shortcut;

  /// Whether it is shown but cannot be chosen.
  final bool disabled;

  /// Called when it is chosen.
  final VoidCallback onSelected;

  /// Creates a command.
  const RefractionCommandItem({
    required this.label,
    this.value,
    this.icon,
    this.shortcut,
    this.disabled = false,
    required this.onSelected,
  });
}

/// A heading and its commands.
class RefractionCommandGroup {
  /// The heading, shown as it is written. Empty, there is none.
  final String heading;

  /// The commands under it.
  final List<RefractionCommandItem> items;

  /// Creates a group.
  const RefractionCommandGroup({this.heading = '', required this.items});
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

  /// The most that the list is high before it scrolls: 300 by default, and no
  /// more than half the window.
  final double? listHeight;

  /// The line that stands for a list without results.
  final Color? emptyForeground;

  /// The width of the edge, in place of that of a menu. The dialog has the one
  /// of a dialog.
  final double? borderWidth;

  /// The shadow, in place of that of a menu. The dialog has the one of a
  /// dialog.
  final List<BoxShadow>? shadow;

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

  /// The chosen chip.
  final Color? chipSelectedBackground;

  /// Its text and check mark.
  final Color? chipSelectedForeground;

  /// The outline of the chosen chip, when it is not that of its fill.
  final Color? chipSelectedBorderColor;

  /// The focus ring of a chip.
  final Color? chipRingColor;

  /// Creates a style. Everything is optional.
  const RefractionCommandStyle({
    this.fieldHeight,
    this.fieldTextStyle,
    this.placeholderColor,
    this.listHeight,
    this.emptyForeground,
    this.borderWidth,
    this.shadow,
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
    this.chipSelectedBorderColor,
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
      listHeight: listHeight ?? other.listHeight,
      emptyForeground: emptyForeground ?? other.emptyForeground,
      borderWidth: borderWidth ?? other.borderWidth,
      shadow: shadow ?? other.shadow,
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
      chipSelectedBorderColor:
          chipSelectedBorderColor ?? other.chipSelectedBorderColor,
      chipRingColor: chipRingColor ?? other.chipRingColor,
    );
  }
}

/// Whether a command stays in the list: what a search is compared with, and
/// what was typed.
typedef RefractionCommandFilter = bool Function(String value, String search);

/// A search field over a list of commands, for a place in a page.
///
/// Typing narrows the commands to those whose label or
/// [RefractionCommandItem.value] contains the text, in capitals or not. The
/// arrows move the highlight, past what is disabled and from one end to the
/// other as well, and Enter chooses.
///
/// See also:
///
///  * `RefractionCommandMenu`, which takes the focus and lies above the page.
class RefractionCommand extends StatelessWidget {
  /// The hint in the search field.
  final String placeholder;

  /// The commands.
  final List<RefractionCommandGroup> groups;

  /// Whether a command stays for what was typed, in place of the search in its
  /// value. While nothing is typed all of them are there.
  final RefractionCommandFilter? filter;

  /// Shown when no command matches.
  final String emptyLabel;

  /// Called with false when Escape is pressed, so that you can put the palette
  /// away. Without it, Escape is for what is around, such as a dialog.
  final ValueChanged<bool>? onOpenChanged;

  /// Whether a line stands between two groups. It goes while somebody searches.
  final bool showSeparators;

  /// What a screen reader calls the search field, instead of the
  /// [placeholder].
  final String? semanticLabel;

  /// The most that all of it is high before its list scrolls. By default only
  /// the list has a limit, [RefractionCommandStyle.listHeight].
  final double? maxHeight;

  /// The text of the search field, when you keep it yourself. Goes with
  /// [onQueryChanged].
  final String? query;

  /// Called with what was typed in the search field.
  final ValueChanged<String>? onQueryChanged;

  /// Whether the search field can be typed in.
  final bool enabled;

  /// Whether the search field takes the focus as it appears.
  final bool autofocus;

  /// The look of the search field, before the theme's own. It has no edge
  /// unless [RefractionCommandStyle.borderWidth] gives it one.
  final RefractionCommandStyle? style;

  /// The look of the surface and the rows, before the theme's own menu style.
  final RefractionMenuStyle? menuStyle;

  /// Creates a palette.
  const RefractionCommand({
    super.key,
    this.placeholder = 'Type a command or search...',
    required this.groups,
    this.filter,
    this.emptyLabel = 'No results found.',
    this.onOpenChanged,
    this.showSeparators = false,
    this.semanticLabel,
    this.maxHeight,
    this.query,
    this.onQueryChanged,
    this.enabled = true,
    this.autofocus = false,
    this.style,
    this.menuStyle,
  });

  @override
  Widget build(BuildContext context) => CommandPalette(
    groups: groups,
    placeholder: placeholder,
    filter: filter,
    emptyLabel: emptyLabel,
    onOpenChanged: onOpenChanged,
    showSeparators: showSeparators,
    semanticLabel: semanticLabel,
    maxHeight: maxHeight,
    style: style,
    menuStyle: menuStyle,
    takesFocus: false,
    lifted: false,
    query: query,
    onQueryChanged: onQueryChanged,
    enabled: enabled,
    autofocus: autofocus,
  );
}
