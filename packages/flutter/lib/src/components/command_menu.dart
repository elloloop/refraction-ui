import 'package:flutter/material.dart';

import '../internal/palette.dart';
import 'command.dart';
import 'dropdown_menu.dart';

/// A searchable command palette that lies above the page — the equivalent of macOS Spotlight or
/// VS Code's command palette.
///
/// Renders a search field followed by [groups] of items. Typing in the field
/// filters items whose [RefractionCommandItem.label] or
/// [RefractionCommandItem.value] contains the (case-insensitive) query. The
/// up/down arrow keys move the highlight, past what is disabled and around the
/// ends, and `Enter` invokes the highlighted item's
/// [RefractionCommandItem.onSelected].
///
/// In a `RefractionPopover` it draws no edge or shadow of its own, as the
/// popover has both.
///
/// Mirrors the shadcn-ui `Command` primitive shipped in the React
/// and Astro Refraction UI packages.
///
/// ```dart
/// RefractionCommandMenu(
///   placeholder: 'Search actions...',
///   groups: [
///     RefractionCommandGroup(
///       heading: 'General',
///       items: [
///         RefractionCommandItem(
///           icon: const Icon(Icons.settings),
///           label: 'Open Settings',
///           shortcut: 'Cmd+,',
///           onSelected: () => openSettings(),
///         ),
///       ],
///     ),
///   ],
/// )
/// ```
class RefractionCommandMenu extends StatelessWidget {
  /// Groups of commands rendered inside the menu.
  final List<RefractionCommandGroup> groups;

  /// Hint text for the search field. Defaults to
  /// `'Type a command or search...'`.
  final String placeholder;

  /// Whether a command stays for what was typed, in place of the search in its
  /// value. While nothing is typed all of them are there.
  final RefractionCommandFilter? filter;

  /// Shown when no command matches.
  final String emptyLabel;

  /// Called with false when Escape is pressed, so that you can put the menu
  /// away. Without it, Escape is for what is around, such as a dialog.
  final ValueChanged<bool>? onOpenChanged;

  /// Whether a line stands between two groups. It goes while somebody searches.
  final bool showSeparators;

  /// What a screen reader calls the search field, instead of the
  /// [placeholder].
  final String? semanticLabel;

  /// The look of the search field, before the theme's own.
  final RefractionCommandStyle? style;

  /// The look of the surface and the rows, before the theme's own menu style.
  final RefractionMenuStyle? menuStyle;

  /// Creates a [RefractionCommandMenu].
  const RefractionCommandMenu({
    super.key,
    required this.groups,
    this.placeholder = 'Type a command or search...',
    this.filter,
    this.emptyLabel = 'No results found.',
    this.onOpenChanged,
    this.showSeparators = false,
    this.semanticLabel,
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
    style: style,
    menuStyle: menuStyle,
    takesFocus: true,
    lifted: true,
  );
}
