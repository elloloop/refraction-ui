import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/menu_host.dart';
import '../internal/menu_look.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_provider.dart';
import 'button.dart';
import 'dropdown_menu.dart';
import 'icon_button.dart';
import 'placement.dart';
import 'segmented_control.dart';
import '../internal/line_icons.dart';

/// How a [RefractionThemeToggle] offers its choices.
enum RefractionThemeToggleVariant {
  /// A button that opens a menu.
  dropdown,

  /// All of them side by side.
  segmented,
}

/// The words of a [RefractionThemeToggle].
@immutable
class RefractionThemeToggleLabels {
  /// What is chosen here, for a screen reader.
  final String theme;

  /// The name of the button of [RefractionThemeToggleVariant.dropdown].
  final String toggle;

  /// The light theme.
  final String light;

  /// The dark theme.
  final String dark;

  /// The theme that goes with the device.
  final String system;

  /// Creates the words of a theme toggle.
  const RefractionThemeToggleLabels({
    this.theme = 'Theme',
    this.toggle = 'Toggle theme',
    this.light = 'Light',
    this.dark = 'Dark',
    this.system = 'System',
  });

  String _of(ThemeMode mode) => switch (mode) {
    ThemeMode.light => light,
    ThemeMode.dark => dark,
    ThemeMode.system => system,
  };
}

/// The look of a [RefractionThemeToggle], down to the pixel.
///
/// Its parts look like their relatives, so it follows the theme's styles for
/// those. Given here, [segmentedControl], [button] and [menu] change the toggle
/// alone.
class RefractionThemeToggleStyle
    extends RefractionComponentStyle<RefractionThemeToggleStyle> {
  /// The width of a segment.
  final double? itemWidth;

  /// The sun, the moon and the screen, in the segments and on the button.
  final double? iconSize;

  /// The segments and their track.
  final RefractionSegmentedControlStyle? segmentedControl;

  /// The button that opens the menu.
  final RefractionIconButtonStyle? button;

  /// The menu.
  final RefractionMenuStyle? menu;

  /// Creates a style. Everything is optional.
  const RefractionThemeToggleStyle({
    this.itemWidth,
    this.iconSize,
    this.segmentedControl,
    this.button,
    this.menu,
  });

  @override
  RefractionThemeToggleStyle merge(RefractionThemeToggleStyle? other) {
    if (other == null) return this;
    return RefractionThemeToggleStyle(
      itemWidth: itemWidth ?? other.itemWidth,
      iconSize: iconSize ?? other.iconSize,
      segmentedControl:
          segmentedControl?.merge(other.segmentedControl) ??
          other.segmentedControl,
      button: button?.merge(other.button) ?? other.button,
      menu: menu?.merge(other.menu) ?? other.menu,
    );
  }
}

/// Lets a person choose light, dark or what their device says. It needs a
/// [RefractionThemeProvider] above it, and changes the choice of that.
///
/// As segments it is one stop of the Tab key, and the arrow keys, Home and End
/// choose. As a button with a menu it takes less room, and its menu starts at
/// the chosen row.
///
/// ```dart
/// const RefractionThemeToggle()
/// ```
class RefractionThemeToggle extends StatelessWidget {
  /// Segments side by side, or a button with a menu.
  final RefractionThemeToggleVariant variant;

  /// The words, in the language of the app.
  final RefractionThemeToggleLabels labels;

  /// The look of this one toggle, before the theme's own theme toggle style.
  final RefractionThemeToggleStyle? style;

  /// Creates a theme toggle.
  const RefractionThemeToggle({
    super.key,
    this.variant = RefractionThemeToggleVariant.segmented,
    this.labels = const RefractionThemeToggleLabels(),
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final look = RefractionComponentStyle.resolve(context, style);
    return switch (variant) {
      RefractionThemeToggleVariant.segmented => _Segments(labels, look),
      RefractionThemeToggleVariant.dropdown => _Dropdown(labels, look),
    };
  }
}

/// The choices, in the order they are shown.
const _modes = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

Widget _iconOf(ThemeMode mode) => RefractionIcon(switch (mode) {
  ThemeMode.light => RefractionIcons.sun,
  ThemeMode.dark => RefractionIcons.moon,
  ThemeMode.system => RefractionIcons.monitor,
});

const _iconSize = 16.0;

class _Segments extends StatelessWidget {
  final RefractionThemeToggleLabels labels;
  final RefractionThemeToggleStyle? look;

  const _Segments(this.labels, this.look);

  @override
  Widget build(BuildContext context) {
    final choice = RefractionThemeProvider.of(context);
    final iconSize = look?.iconSize ?? _iconSize;
    // A segment that holds an icon alone has a width in place of room left and
    // right.
    final icons = RefractionSegmentedControlStyle(
      iconSize: iconSize,
      // The outline is part of the width, as on the web.
      segmentPadding: math.max(
        0,
        ((look?.itemWidth ?? 32) - iconSize) / 2 -
            (look?.segmentedControl?.borderWidth ??
                context.refractionTheme.borderWidth),
      ),
    );
    return RefractionSegmentedControl<ThemeMode>(
      value: choice.mode,
      onChanged: choice.setMode,
      semanticLabel: labels.theme,
      style: look?.segmentedControl?.merge(icons) ?? icons,
      items: [
        for (final mode in _modes)
          RefractionSegmentedControlItem(
            value: mode,
            label: labels._of(mode),
            icon: _iconOf(mode),
            showLabel: false,
          ),
      ],
    );
  }
}

class _Dropdown extends StatefulWidget {
  final RefractionThemeToggleLabels labels;
  final RefractionThemeToggleStyle? look;

  const _Dropdown(this.labels, this.look);

  @override
  State<_Dropdown> createState() => _DropdownState();
}

class _DropdownState extends State<_Dropdown> {
  final _button = FocusNode(canRequestFocus: false, skipTraversal: true);

  /// Around each row, to find what in it takes the focus.
  final _rows = {
    for (final mode in _modes)
      mode: FocusNode(canRequestFocus: false, skipTraversal: true),
  };
  bool _open = false;

  /// Whether a press, not a key, opened the menu: the row it starts on has no
  /// ring then, until a key is used.
  bool _pointed = false;

  @override
  void dispose() {
    _button.dispose();
    for (final row in _rows.values) {
      row.dispose();
    }
    super.dispose();
  }

  void _onOpenChanged(bool open) {
    if (!mounted) return;
    setState(() {
      _open = open;
      _pointed = !_button.hasFocus;
    });
    if (!open) return;
    final chosen = _rows[RefractionThemeProvider.of(context).mode]!;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) chosen.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  /// The button, which keeps the look it has under the pointer while its menu
  /// is open.
  RefractionIconButtonStyle _buttonStyle(BuildContext context) {
    final theme = context.refractionTheme;
    final own = widget.look?.button;
    final themed = theme.componentStyle<RefractionIconButtonStyle>();
    final style = RefractionIconButtonStyle(
      iconSize: widget.look?.iconSize ?? _iconSize,
    );
    final colors = buttonColors(
      RefractionButtonVariant.ghost,
      theme,
      hovered: true,
      enabled: true,
      style: buttonLook(
        theme,
        [
          own?.of(RefractionIconButtonSize.sm).button,
          themed?.of(RefractionIconButtonSize.sm).button,
        ],
        RefractionButtonVariant.ghost,
        RefractionButtonSize.iconSm,
      ),
    );
    final open = RefractionIconButtonStyle(
      button: RefractionButtonStyle(
        background: colors.background,
        foreground: colors.foreground,
      ),
    );
    final closed = own?.merge(style) ?? style;
    return _open ? open.merge(closed) : closed;
  }

  KeyEventResult _onRowKey(FocusNode node, KeyEvent event) {
    if (_pointed && event is KeyDownEvent) setState(() => _pointed = false);
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final choice = RefractionThemeProvider.of(context);
    final labels = widget.labels;
    const noRing = RefractionMenuStyle(focusRingColor: Colors.transparent);
    return RefractionDropdownMenu(
      align: RefractionPlacementAlign.end,
      semanticLabel: labels.theme,
      style: _pointed ? noRing.merge(widget.look?.menu) : widget.look?.menu,
      onOpenChanged: _onOpenChanged,
      trigger: Focus(
        focusNode: _button,
        includeSemantics: false,
        child: RefractionIconButton(
          icon: _iconOf(choice.mode),
          label: labels.toggle,
          // The menu around it hears the press.
          onPressed: () {},
          size: RefractionIconButtonSize.sm,
          // It would only repeat the name, over the open menu.
          showTooltip: false,
          style: _buttonStyle(context),
        ),
      ),
      items: [
        for (final mode in _modes)
          _ModeRow(
            label: labels._of(mode),
            icon: _iconOf(mode),
            focusNode: _rows[mode]!,
            chosen: mode == choice.mode,
            onKeyEvent: _onRowKey,
            onSelected: () => choice.setMode(mode),
          ),
      ],
    );
  }
}

/// One of the choices in the menu, with a check at the end of the chosen one.
class _ModeRow extends RefractionDropdownEntry implements MenuEntryLabel {
  @override
  final String label;
  final Widget icon;
  final FocusNode focusNode;
  final bool chosen;
  final VoidCallback onSelected;
  final FocusOnKeyEventCallback onKeyEvent;

  const _ModeRow({
    required this.label,
    required this.icon,
    required this.focusNode,
    required this.chosen,
    required this.onSelected,
    required this.onKeyEvent,
  });

  @override
  List<Widget> build(BuildContext context) => [
    MergeSemantics(
      child: Semantics(
        checked: chosen,
        inMutuallyExclusiveGroup: true,
        child: Focus(
          focusNode: focusNode,
          includeSemantics: false,
          onKeyEvent: onKeyEvent,
          child: MenuButtonRow(
            label: label,
            icon: icon,
            // Every row keeps the room of the check, so that the menu does not
            // change its width with the choice.
            trailing: Visibility(
              visible: chosen,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: const MenuIndicator(RefractionIcons.check),
            ),
            onPressed: onSelected,
          ),
        ),
      ),
    ),
  ];
}
