import 'package:flutter/material.dart';

import '../internal/palette.dart';
import 'command.dart';
import 'dropdown_menu.dart';

/// A searchable command palette — the equivalent of macOS Spotlight or
/// VS Code's command palette.
///
/// Renders a search field followed by [groups] of items. Typing in the field
/// filters items whose [RefractionCommandItem.label] contains the (case-
/// insensitive) query. Use the up/down arrow keys to move the highlight and
/// `Enter` to invoke the highlighted item's [RefractionCommandItem.onSelected].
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

  /// The look of the search field, before the theme's own.
  final RefractionCommandStyle? style;

  /// The look of the surface and the rows, before the theme's own menu style.
  final RefractionMenuStyle? menuStyle;

  /// Creates a [RefractionCommandMenu].
  const RefractionCommandMenu({
    super.key,
    required this.groups,
    this.placeholder = 'Type a command or search...',
    this.style,
    this.menuStyle,
  });

  @override
  Widget build(BuildContext context) => CommandPalette(
    groups: groups,
    placeholder: placeholder,
    maxHeight: 400,
    style: style,
    menuStyle: menuStyle,
    wraps: false,
    takesFocus: true,
    lifted: true,
  );
}
