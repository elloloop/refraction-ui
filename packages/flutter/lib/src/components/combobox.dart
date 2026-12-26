import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/anchored_panel.dart';
import '../internal/menu_look.dart';
import '../internal/multi_combobox_logic.dart';
import '../internal/palette.dart';
import '../internal/picker_surface.dart';
import '../internal/select_field.dart';
import '../theme/refraction_component_style.dart';
import 'command.dart';
import 'dropdown_menu.dart';

/// An item in a [RefractionCombobox].
class RefractionComboboxItem<T> {
  /// The underlying value of the item.
  final T value;

  /// The text displayed for the item in the list and when selected.
  final String label;

  /// Creates a new combobox item.
  const RefractionComboboxItem({required this.value, required this.label});
}

/// The look of a [RefractionCombobox], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionComboboxStyle
    extends RefractionComponentStyle<RefractionComboboxStyle>
    implements SelectFieldStyle {
  /// The fill of the field.
  @override
  final Color? background;

  /// What was chosen.
  @override
  final Color? foreground;

  /// The words shown while nothing is chosen.
  @override
  final Color? placeholderColor;

  /// The arrow at the end.
  @override
  final Color? iconColor;

  /// The outline.
  @override
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  @override
  final Color? hoverBorderColor;

  /// The ring while the field is open or has the keyboard's focus.
  @override
  final Color? focusRingColor;

  /// The width of the outline.
  @override
  final double? borderWidth;

  /// The corners.
  @override
  final BorderRadius? borderRadius;

  /// The least height.
  @override
  final double? height;

  /// The room inside the field.
  @override
  final EdgeInsetsGeometry? padding;

  /// The text, over the theme's body text.
  @override
  final TextStyle? textStyle;

  /// The shadows under the field.
  @override
  final List<BoxShadow>? shadow;

  /// The list, before the theme's menu style.
  @override
  final RefractionMenuStyle? menu;

  /// Creates a style. Everything is optional.
  const RefractionComboboxStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadow,
    this.menu,
  });

  @override
  RefractionComboboxStyle merge(RefractionComboboxStyle? other) {
    if (other == null) return this;
    return RefractionComboboxStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      iconColor: iconColor ?? other.iconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      menu: menu?.merge(other.menu) ?? other.menu,
    );
  }
}

/// A field to choose one of many options, with a search box over the list.
///
/// The closed field lines up with a `RefractionInput` beside it. A press, Down,
/// Up, Enter or Space opens the list. There typing narrows it, the arrows, Home
/// and End move, Enter chooses, and Escape or a press anywhere else closes it.
///
/// ```dart
/// RefractionCombobox<String>(
///   value: selectedCity,
///   items: const [
///     RefractionComboboxItem(value: 'sf', label: 'San Francisco'),
///     RefractionComboboxItem(value: 'nyc', label: 'New York'),
///   ],
///   onChanged: (val) => setState(() => selectedCity = val),
///   placeholder: 'Select a city...',
/// );
/// ```
class RefractionCombobox<T> extends StatefulWidget {
  /// The options available to select.
  final List<RefractionComboboxItem<T>> items;

  /// The currently selected value, or `null`.
  final T? value;

  /// Called when an item is selected.
  final ValueChanged<T?>? onChanged;

  /// Text shown when no value is selected.
  final String placeholder;

  /// Text shown in the search input inside the popover.
  final String searchPlaceholder;

  /// Text shown when no items match the search query.
  final String emptyText;

  /// Whether the combobox is disabled.
  final bool disabled;

  /// The look of this one combobox, before the theme's own combobox style.
  final RefractionComboboxStyle? style;

  /// Creates a [RefractionCombobox].
  const RefractionCombobox({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.placeholder = 'Select an option...',
    this.searchPlaceholder = 'Search...',
    this.emptyText = 'No options found.',
    this.disabled = false,
    this.style,
  });

  @override
  State<RefractionCombobox<T>> createState() => _RefractionComboboxState<T>();
}

class _RefractionComboboxState<T> extends State<RefractionCombobox<T>> {
  static const _maxPanelHeight = 300.0;

  final _panel = OverlayPortalController();
  final _scroll = ScrollController();
  final _query = TextEditingController();

  /// Tab leaves the list, and does not stop here on its way.
  final _search = FocusNode(
    debugLabel: 'RefractionCombobox search',
    skipTraversal: true,
  );
  final _field = FocusNode(debugLabel: 'RefractionCombobox');

  /// The row that Enter chooses.
  int _active = -1;

  /// Whether a key was the last thing used: only then the focus has a ring.
  bool _keyed = true;
  double _rowExtent = 0;
  EdgeInsets _room = EdgeInsets.zero;

  List<RefractionComboboxItem<T>> get _matches => [
    for (final item in widget.items)
      if (queryMatches(item.label, _query.text)) item,
  ];

  @override
  void didUpdateWidget(RefractionCombobox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Hiding marks the overlay for a rebuild, which cannot be done here.
    if (_panel.isShowing && widget.disabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _query.dispose();
    _search.dispose();
    _field.dispose();
    super.dispose();
  }

  void _open({required bool byKey}) {
    _query.clear();
    final chosen = widget.items.indexWhere(
      (item) => item.value == widget.value,
    );
    setState(() {
      _keyed = byKey;
      _active = chosen < 0 && widget.items.isNotEmpty ? 0 : chosen;
      _panel.show();
    });
    // Once the search box is there to take it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_panel.isShowing) return;
      _search.requestFocus();
      _reveal();
    });
  }

  void _close() {
    if (_panel.isShowing) setState(_panel.hide);
  }

  /// Closes it, with the focus back on the field.
  void _closeAndReturn({bool byKey = false}) {
    if (!_panel.isShowing) return;
    _keyed = byKey;
    _close();
    _field.requestFocus();
  }

  void _toggle() => _panel.isShowing ? _closeAndReturn() : _open(byKey: false);

  void _reveal() => revealRow(_scroll, _active, _rowExtent, padding: _room);

  void _onQuery(String _) {
    setState(() => _active = _matches.isEmpty ? -1 : 0);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _choose(int index, {bool byKey = false}) {
    final matches = _matches;
    if (index < 0 || index >= matches.length) return;
    _closeAndReturn(byKey: byKey);
    widget.onChanged?.call(matches[index].value);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (!_keyed) setState(() => _keyed = true);
    final key = event.logicalKey;
    final enters =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    if (!_panel.isShowing) {
      if (widget.disabled ||
          event is! KeyDownEvent ||
          !enters &&
              key != LogicalKeyboardKey.space &&
              key != LogicalKeyboardKey.arrowDown &&
              key != LogicalKeyboardKey.arrowUp) {
        return KeyEventResult.ignored;
      }
      _open(byKey: true);
      return KeyEventResult.handled;
    }
    // While an input method is composing, the keys are its own.
    if (_query.value.composing.isValid) return KeyEventResult.ignored;
    if (enters) {
      // Not again and again while the key is held.
      if (event is KeyDownEvent) _choose(_active, byKey: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _closeAndReturn(byKey: true);
      return KeyEventResult.handled;
    }
    final keyboard = HardwareKeyboard.instance;
    if (key == LogicalKeyboardKey.tab) {
      _closeAndReturn(byKey: true);
      keyboard.isShiftPressed ? _field.previousFocus() : _field.nextFocus();
      return KeyEventResult.handled;
    }
    // With a modifier a cursor key moves or selects in the text.
    if (keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final (from, step) = switch (key) {
      LogicalKeyboardKey.arrowDown => (_active, 1),
      LogicalKeyboardKey.arrowUp => (_active, -1),
      LogicalKeyboardKey.home => (-1, 1),
      LogicalKeyboardKey.end => (-1, -1),
      _ => (0, 0),
    };
    if (step == 0) return KeyEventResult.ignored;
    setState(() {
      _active = stepEnabled(List.filled(_matches.length, true), from, step);
    });
    _reveal();
    return KeyEventResult.handled;
  }

  Widget _buildPanel(BuildContext context) {
    final look = MenuLook.of(context);
    final matches = _matches;
    _rowExtent = choiceRowExtent(context);
    _room = look.padding;
    return PickerListSurface(
      child: Padding(
        // So that the line under the search box ends at the edge.
        padding: EdgeInsets.all(look.borderWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PaletteField(
              controller: _query,
              focusNode: _search,
              placeholder: widget.searchPlaceholder,
              style: RefractionCommandStyle(
                fieldHeight: look.touch
                    ? look.theme.controlHeightLg
                    : look.theme.controlHeightMd,
              ),
              onChanged: _onQuery,
              // A keyboard on screen has no Enter key to read; its action key
              // chooses.
              onEditingComplete: () => _choose(_active),
            ),
            if (matches.isEmpty)
              MenuEmpty(widget.emptyText)
            else
              Flexible(
                child: ListView.builder(
                  controller: _scroll,
                  shrinkWrap: true,
                  padding: _room,
                  itemExtent: _rowExtent,
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    final chosen = matches[index].value == widget.value;
                    return ChoiceRow(
                      chosen: chosen,
                      active: index == _active,
                      onTap: () => _choose(index),
                      onPointed: () {
                        if (index != _active) setState(() => _active = index);
                      },
                      child: ChoiceLabel(
                        matches[index].label,
                        chosen: chosen,
                        oneLine: true,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final chosen = widget.items
        .where((item) => item.value == widget.value)
        .firstOrNull;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKey,
      onFocusChange: (inside) {
        if (inside) return;
        _close();
        _keyed = true;
      },
      // A press on the field or a row is not one outside the search box, which
      // would take the focus away.
      child: TextFieldTapRegion(
        child: TapRegion(
          groupId: this,
          onTapOutside: (_) => _closeAndReturn(),
          child: AnchoredPanel(
            controller: _panel,
            maxHeight: _maxPanelHeight,
            panelBuilder: (_) => TextFieldTapRegion(
              child: TapRegion(
                groupId: this,
                child: MenuStyleScope(
                  style: style?.menu,
                  child: Builder(builder: _buildPanel),
                ),
              ),
            ),
            child: SelectTrigger(
              style: style,
              focusNode: _field,
              onPressed: widget.disabled ? null : _toggle,
              open: _panel.isShowing,
              empty: chosen == null,
              dimmed: widget.disabled,
              ringed: _keyed,
              child: Text(chosen?.label ?? widget.placeholder),
            ),
          ),
        ),
      ),
    );
  }
}
