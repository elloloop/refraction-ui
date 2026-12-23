import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/dropdown_menu.dart';
import '../theme/refraction_theme.dart';
import 'typeahead.dart';

/// What the package's menus share around a [MenuAnchor] filled with
/// [RefractionDropdownEntry]s: the surface, the first row's focus, typing to
/// find a row, Home, End and Tab, and giving the focus back.
///
/// For the package's own widgets. The owner holds one for as long as it lives
/// and disposes it.
class MenuHost {
  final controller = MenuController();

  /// The focus the menu comes from. It must be inside the anchor's child so
  /// that Escape reaches the menu from it.
  final FocusNode anchorFocus;

  /// How long a pause ends a typed word.
  static const typeaheadPause = Duration(milliseconds: 500);

  MenuHost({required this.anchorFocus});

  final _levels = <String, _Level>{};
  FocusNode? _returnTo;
  Timer? _pause;
  String _typed = '';

  void dispose() => _pause?.cancel();

  /// Opens the menu. With [focusFirst] the first row takes the focus, as a
  /// keyboard expects; otherwise the focus waits at the anchor.
  void open({bool focusFirst = false}) {
    if (!controller.isOpen) _returnTo = FocusManager.instance.primaryFocus;
    _typed = '';
    controller.open();
    anchorFocus.requestFocus();
    if (focusFirst) {
      WidgetsBinding.instance.addPostFrameCallback((_) => focusEnd());
    }
  }

  /// Focuses the first row, or the last one.
  void focusEnd({bool last = false}) {
    final rows = _levels['']?.enabled() ?? const [];
    if (rows.isNotEmpty) (last ? rows.last : rows.first).focus.requestFocus();
  }

  /// Gives the focus back, unless a press elsewhere has already moved it.
  void restoreFocus() {
    final now = FocusManager.instance.primaryFocus;
    final inMenu =
        now == null ||
        now is FocusScopeNode ||
        now == anchorFocus ||
        _levels.values.any(
          (level) =>
              level.rows.values.any((row) => now.ancestors.contains(row.focus)),
        );
    final target = _returnTo;
    if (inMenu && target?.context != null) target!.requestFocus();
    _returnTo = null;
  }

  /// The arrows that enter the menu from its anchor.
  KeyEventResult onAnchorKey(KeyEvent event) {
    if (!controller.isOpen || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.home) {
      focusEnd();
    } else if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.end) {
      focusEnd(last: true);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  KeyEventResult _onRowKey(_Level level, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.tab) {
      final from = _returnTo;
      controller.close();
      if (from != null && from.context != null) {
        from.requestFocus();
        final back = keyboard.isShiftPressed;
        // Once the rows are gone, or the focus would move to one of them.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (from.context != null) {
            back ? from.previousFocus() : from.nextFocus();
          }
        });
      }
      return KeyEventResult.handled;
    }
    final rows = level.enabled();
    final current = rows.indexWhere((row) => row.focus.hasFocus);
    final int next;
    if (event.logicalKey == LogicalKeyboardKey.home) {
      next = 0;
    } else if (event.logicalKey == LogicalKeyboardKey.end) {
      next = rows.length - 1;
    } else {
      final letter = event.character;
      if (letter == null || letter.length != 1 || letter.trim().isEmpty) {
        return KeyEventResult.ignored;
      }
      _pause?.cancel();
      _pause = Timer(typeaheadPause, () => _typed = '');
      _typed += letter.toLowerCase();
      next = typeaheadIndex(
        [for (final row in rows) row.label],
        _typed,
        current,
      );
    }
    if (next >= 0 && next < rows.length) {
      rows[next].focus.requestFocus();
    }
    return KeyEventResult.handled;
  }

  /// The rows to give a [MenuAnchor] for [entries].
  List<Widget> rows(
    BuildContext context,
    List<RefractionDropdownEntry> entries,
  ) => _rows(context, entries, '');

  List<Widget> _rows(
    BuildContext context,
    List<RefractionDropdownEntry> entries,
    String path,
  ) {
    final level = _levels.putIfAbsent(path, _Level.new);
    final out = <Widget>[];
    void add(Widget child, [String? label]) => out.add(
      _Row(
        level: level,
        index: out.length,
        label: label,
        onKey: (event) => _onRowKey(level, event),
        child: child,
      ),
    );
    void addEntry(RefractionDropdownEntry entry, String path) {
      switch (entry) {
        case RefractionDropdownGroup():
          final heading = RefractionDropdownGroup(
            label: entry.label,
            children: const [],
          );
          heading.build(context).forEach(add);
          for (final (i, child) in entry.children.indexed) {
            addEntry(child, '$path.$i');
          }
        case RefractionDropdownSubmenu():
          final submenu = RefractionDropdownSubmenu(
            icon: entry.icon,
            label: entry.label,
            disabled: entry.disabled,
            children: [_Built(_rows(context, entry.children, '$path/'))],
          );
          for (final child in submenu.build(context)) {
            add(child, entry.label);
          }
        default:
          final label = switch (entry) {
            RefractionDropdownItem() => entry.label,
            MenuEntryLabel() => (entry as MenuEntryLabel).label,
            _ => null,
          };
          for (final child in entry.build(context)) {
            add(child, label);
          }
      }
    }

    for (final (i, entry) in entries.indexed) {
      addEntry(entry, '$path$i');
    }
    return out;
  }

  /// The menu's colours and edge, for the menu and its submenus.
  Widget themed(
    BuildContext context, {
    required double width,
    required Widget child,
  }) {
    final theme = context.refractionTheme;
    return Theme(
      data: Theme.of(context).copyWith(
        menuTheme: MenuThemeData(
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(theme.colors.popover),
            surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
            elevation: const WidgetStatePropertyAll(4),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(theme.radiusMd),
                side: BorderSide(color: theme.colors.border),
              ),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(vertical: 4),
            ),
            minimumSize: WidgetStatePropertyAll(Size(width, 0)),
          ),
        ),
      ),
      child: child,
    );
  }
}

/// An entry that typing can find although it is not a dropdown item.
abstract interface class MenuEntryLabel {
  String get label;
}

class _Built extends RefractionDropdownEntry {
  final List<Widget> widgets;

  const _Built(this.widgets);

  @override
  List<Widget> build(BuildContext context) => widgets;
}

/// The rows of one menu or submenu that are on screen.
class _Level {
  final rows = <int, _RowState>{};

  /// The rows that can take the focus, from top to bottom.
  List<({FocusNode focus, String? label})> enabled() => [
    for (final index in rows.keys.toList()..sort())
      if (rows[index]!.focus.traversalDescendants.firstOrNull case final node?)
        (focus: node, label: rows[index]!.widget.label),
  ];
}

class _Row extends StatefulWidget {
  final _Level level;
  final int index;
  final String? label;
  final KeyEventResult Function(KeyEvent event) onKey;
  final Widget child;

  const _Row({
    required this.level,
    required this.index,
    required this.label,
    required this.onKey,
    required this.child,
  });

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  final focus = FocusNode(canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    widget.level.rows[widget.index] = this;
  }

  @override
  void didUpdateWidget(_Row oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.level.rows[oldWidget.index] == this) {
      oldWidget.level.rows.remove(oldWidget.index);
    }
    widget.level.rows[widget.index] = this;
  }

  @override
  void dispose() {
    if (widget.level.rows[widget.index] == this) {
      widget.level.rows.remove(widget.index);
    }
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: focus,
    includeSemantics: false,
    onKeyEvent: (_, event) => widget.onKey(event),
    child: widget.child,
  );
}
