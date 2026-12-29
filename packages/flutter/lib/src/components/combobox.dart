import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/anchored_panel.dart';
import '../internal/corrected_style.dart';
import '../internal/field_frame.dart';
import '../internal/field_size.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/menu_look.dart';
import '../internal/multi_combobox_logic.dart';
import '../internal/palette.dart';
import '../internal/picker_surface.dart';
import '../internal/select_field.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'command.dart';
import 'dropdown_menu.dart';
import 'field.dart';
import 'input.dart';
import 'placement.dart';
import 'popover.dart';
import '../internal/line_icons.dart';

/// An item in a [RefractionCombobox].
class RefractionComboboxItem<T> {
  /// The underlying value of the item.
  final T value;

  /// The text displayed for the item in the list and when selected. It is also
  /// what is searched.
  final String label;

  /// Shown before the label in the list, such as an icon. Decoration only.
  final Widget? leading;

  /// Whether it is shown but cannot be chosen.
  final bool disabled;

  /// Creates a new combobox item.
  const RefractionComboboxItem({
    required this.value,
    required this.label,
    this.leading,
    this.disabled = false,
  });
}

/// The height of a [RefractionCombobox].
enum RefractionComboboxSize {
  /// 32 high, with small text, for filter bars.
  sm,

  /// 40 high, like an input.
  defaultSize,

  /// 44 high, with larger text.
  lg,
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

  /// The words shown while nothing is chosen, or typed.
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

  /// The outline and ring of an invalid field.
  final Color? invalidColor;

  /// The ring while the field is open or has the keyboard's focus.
  @override
  final Color? focusRingColor;

  /// The width of the outline.
  @override
  final double? borderWidth;

  /// The corners.
  @override
  final BorderRadius? borderRadius;

  /// The least height. Replaces the one of the size.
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

  /// The line shown when nothing matches.
  final Color? emptyColor;

  /// How much shows of a field that is disabled, from 0 to 1.
  final double? disabledOpacity;

  /// What is different in a field of one size, before the other fields of this
  /// style.
  final Map<RefractionComboboxSize, RefractionComboboxStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionComboboxStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.invalidColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadow,
    this.menu,
    this.emptyColor,
    this.disabledOpacity,
    this.sizes = const {},
  });

  /// This style with what it says about [size].
  RefractionComboboxStyle of(RefractionComboboxSize size) =>
      sizes[size]?.merge(this) ?? this;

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
      invalidColor: invalidColor ?? other.invalidColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      menu: menu?.merge(other.menu) ?? other.menu,
      emptyColor: emptyColor ?? other.emptyColor,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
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
///   placeholder: 'Select a city…',
/// );
/// ```
///
/// With [RefractionCombobox.field] it is one field to type in, without a search
/// box in the list.
///
/// While no [value] is given it keeps the choice itself, starting with
/// [initialValue], and [onChanged] only tells you of it. A [RefractionPopoverController] opens and
/// closes the list from code.
///
/// See also:
///
///  * [RefractionMultiCombobox], which picks several.
///  * [RefractionSelect], for a list short enough to go without a search.
class RefractionCombobox<T> extends StatefulWidget {
  /// The options available to select.
  final List<RefractionComboboxItem<T>> items;

  /// The chosen value. While it is null the combobox keeps the choice itself;
  /// going from a value back to null takes the choice away.
  final T? value;

  /// The value chosen at first, for a combobox that keeps the choice itself. Not
  /// together with [value].
  final T? initialValue;

  /// Called when an item is selected.
  final ValueChanged<T?>? onChanged;

  /// How an item is matched with what is typed, instead of looking for the text
  /// in its label.
  final bool Function(RefractionComboboxItem<T> item, String query)? filter;

  /// Whether the letters of a label that match what is typed are marked.
  final bool marksMatches;

  /// Text shown when no value is selected, or in a field to type in while
  /// nothing is typed.
  final String placeholder;

  /// Text shown in the search box over the list.
  final String searchPlaceholder;

  /// Text shown when no items match the search query.
  final String emptyText;

  /// Whether the combobox is disabled.
  final bool disabled;

  /// Whether the choice is wrong, or missing: the outline and the ring say so,
  /// and so does a screen reader. It is also while the [RefractionField] around it
  /// has an error.
  final bool invalid;

  /// What a screen reader calls the field, where no [RefractionField] around it
  /// has a label.
  final String? semanticLabel;

  /// Optional externally-managed focus node of the closed field, such as one to
  /// go to the first field that is wrong.
  final FocusNode? focusNode;

  /// Called when the list opens and when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Opens and closes the list from code. Without one only the reader does.
  final RefractionPopoverController? controller;

  /// The height, which grows with larger text.
  final RefractionComboboxSize size;

  /// The look of this one combobox, before the theme's own combobox style.
  final RefractionComboboxStyle? style;

  /// Which edges of the list and the field line up.
  final RefractionPlacementAlign align;

  /// Between the field and the list. The theme's smallest spacing when null.
  final double? sideOffset;

  final bool _typesInField;

  /// Creates a [RefractionCombobox]: a button that opens a list with a search
  /// box.
  const RefractionCombobox({
    super.key,
    required this.items,
    this.value,
    this.initialValue,
    this.onChanged,
    this.filter,
    this.marksMatches = false,
    this.placeholder = 'Select…',
    this.searchPlaceholder = 'Search…',
    this.emptyText = 'No results.',
    this.disabled = false,
    this.invalid = false,
    this.semanticLabel,
    this.focusNode,
    this.onOpenChanged,
    this.controller,
    this.size = RefractionComboboxSize.defaultSize,
    this.style,
    this.align = RefractionPlacementAlign.start,
    this.sideOffset,
  }) : _typesInField = false,
       assert(
         value == null || initialValue == null,
         'A combobox has a value or an initialValue, not both.',
       );

  /// Creates a combobox that is one field to type in.
  ///
  /// It shows the label of the value, and empties for typing while the list is
  /// open. The focus, a press, Down, Up and typing open the list. Closing it
  /// without a choice brings the label back, selected, so that typing starts a
  /// new search.
  const RefractionCombobox.field({
    super.key,
    required this.items,
    this.value,
    this.initialValue,
    this.onChanged,
    this.filter,
    this.marksMatches = false,
    this.placeholder = 'Search…',
    this.emptyText = 'No results.',
    this.disabled = false,
    this.invalid = false,
    this.semanticLabel,
    this.focusNode,
    this.onOpenChanged,
    this.controller,
    this.size = RefractionComboboxSize.defaultSize,
    this.style,
    this.align = RefractionPlacementAlign.start,
    this.sideOffset,
  }) : _typesInField = true,
       searchPlaceholder = placeholder,
       assert(
         value == null || initialValue == null,
         'A combobox has a value or an initialValue, not both.',
       );

  @override
  State<RefractionCombobox<T>> createState() => _RefractionComboboxState<T>();
}

class _RefractionComboboxState<T> extends State<RefractionCombobox<T>> {
  /// The most the list is high, and the panel with the search box over it.
  static const _maxListHeight = 300.0;
  static const _maxPanelHeight = 384.0;

  /// The least width of the panel, beside a narrow field.
  static const _minPanelWidth = 160.0;

  final _panel = OverlayPortalController();
  final _scroll = ScrollController();

  /// What is typed. In a field to type in it is the label of the value while the
  /// list is closed.
  late final _text = TextEditingController(
    text: widget._typesInField ? _chosenLabel : null,
  );

  /// Tab leaves the list, and does not stop here on its way.
  final _search = FocusNode(
    debugLabel: 'RefractionCombobox search',
    skipTraversal: true,
  );
  FocusNode? _ownField;
  FocusNode get _field =>
      widget.focusNode ??
      (_ownField ??= FocusNode(debugLabel: 'RefractionCombobox'));

  /// In place of one from the page.
  late final _ownController = RefractionPopoverController();
  RefractionPopoverController get _controller =>
      widget.controller ?? _ownController;

  late T? _own = widget.initialValue;
  T? get _value => widget.value ?? _own;

  /// The row that Enter chooses.
  int _active = -1;

  /// Whether a key was the last thing used: only then the focus has a ring.
  bool _keyed = true;

  /// Whether typing is what opens the list, which then starts with that text.
  bool _opensByTyping = false;

  /// Whether the focus left with the whole window, and not to another field.
  bool _leftWithWindow = false;
  double _rowExtent = 0;
  EdgeInsets _room = EdgeInsets.zero;

  RefractionComboboxItem<T>? get _chosen =>
      widget.items.where((item) => item.value == _value).firstOrNull;

  String get _chosenLabel => _chosen?.label ?? '';

  List<RefractionComboboxItem<T>> get _matches {
    final query = _text.text;
    final matches =
        widget.filter ?? (item, typed) => queryMatches(item.label, typed);
    return [
      for (final item in widget.items)
        if (matches(item, query)) item,
    ];
  }

  static List<bool> _enabled(List<RefractionComboboxItem<Object?>> items) => [
    for (final item in items) !item.disabled,
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_sync);
    if (!_controller.isOpen) return;
    widget.disabled ? _controller.close() : _show();
  }

  @override
  void didUpdateWidget(RefractionCombobox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.controller ?? _ownController;
    if (old != _controller) {
      old
        ..removeListener(_sync)
        ..close();
      _controller.addListener(_sync);
      // A panel cannot come or go in the middle of a build.
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }
    // A value that is taken away takes the choice with it.
    if (oldWidget.value != null && widget.value == null) _own = null;
    if (widget.disabled) _controller.close();
    if (widget._typesInField &&
        !_panel.isShowing &&
        _text.text != _chosenLabel) {
      _showLabel();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_sync)
      ..close();
    _ownController.dispose();
    _scroll.dispose();
    _text.dispose();
    _search.dispose();
    _ownField?.dispose();
    super.dispose();
  }

  /// Puts the label of the value in a field to type in. It is selected while the
  /// field has the focus, so that typing replaces it.
  void _showLabel() {
    final label = _chosenLabel;
    _text.value = TextEditingValue(
      text: label,
      selection: _field.hasFocus
          ? TextSelection(baseOffset: 0, extentOffset: label.length)
          : const TextSelection.collapsed(offset: 0),
    );
  }

  /// Follows [_controller], which says whether the list is open.
  void _sync() {
    final open = _controller.isOpen;
    if (!mounted || open == _panel.isShowing) return;
    if (open && widget.disabled) return _controller.close();
    setState(open ? _show : _hide);
    widget.onOpenChanged?.call(open);
  }

  void _show() {
    if (!_opensByTyping) _text.clear();
    _opensByTyping = false;
    final matches = _matches;
    _active = _text.text.isEmpty
        ? matches.indexWhere((item) => item.value == _value && !item.disabled)
        : -1;
    if (_active < 0) _active = stepEnabled(_enabled(matches), -1, 1);
    _panel.show();
    // Once the search box is there to take it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_panel.isShowing) return;
      (widget._typesInField ? _field : _search).requestFocus();
      _reveal();
    });
  }

  void _hide() {
    _panel.hide();
    if (_search.hasFocus) _field.requestFocus();
    widget._typesInField ? _showLabel() : _text.clear();
  }

  void _open({required bool byKey}) {
    if (widget.disabled || _controller.isOpen) return;
    _keyed = byKey;
    _controller.open();
  }

  /// Closes it, with the focus back on the field.
  void _close({bool byKey = false}) {
    if (!_controller.isOpen) return;
    _keyed = byKey;
    _controller.close();
  }

  void _toggle() => _controller.isOpen ? _close() : _open(byKey: false);

  void _reveal() => revealRow(_scroll, _active, _rowExtent, padding: _room);

  void _onTyped(String _) {
    if (!_controller.isOpen) {
      _opensByTyping = true;
      return _open(byKey: true);
    }
    setState(() => _active = stepEnabled(_enabled(_matches), -1, 1));
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _choose(int index, {bool byKey = false}) {
    final matches = _matches;
    // The keyboard on a screen may say once more what a key has done.
    if (!_controller.isOpen ||
        index < 0 ||
        index >= matches.length ||
        matches[index].disabled) {
      return;
    }
    final value = matches[index].value;
    _own = value;
    _close(byKey: byKey);
    widget.onChanged?.call(value);
  }

  /// What the action key of a keyboard on screen does, which has no Enter key to
  /// read.
  void _onAction() {
    if (_controller.isOpen) {
      _choose(_active);
    } else if (!_keyed) {
      _field.unfocus();
    }
  }

  void _onFocusChange(bool inside) {
    final cameBack = _leftWithWindow;
    final window = WidgetsBinding.instance.lifecycleState;
    _leftWithWindow =
        !inside && window != null && window != AppLifecycleState.resumed;
    if (_leftWithWindow) return;
    if (!inside) {
      _close();
      _keyed = true;
    } else if (widget._typesInField && !cameBack) {
      _open(byKey: true);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (!_keyed) setState(() => _keyed = true);
    // While an input method is composing, the keys are its own.
    if (_text.value.composing.isValid) return KeyEventResult.ignored;
    final open = _controller.isOpen;
    final key = event.logicalKey;
    final enters =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter;
    final keyboard = HardwareKeyboard.instance;
    // With a modifier a cursor key moves or selects in the text. Alt and an
    // arrow open a list everywhere.
    final edits =
        keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        open && keyboard.isAltPressed;
    if (!open) {
      final opens = switch (key) {
        LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowUp => !edits,
        LogicalKeyboardKey.space => !widget._typesInField,
        _ => enters && !widget._typesInField,
      };
      if (widget.disabled || !opens) return KeyEventResult.ignored;
      // A key that chose and is still held does not open it again.
      if (event is KeyDownEvent) _open(byKey: true);
      return KeyEventResult.handled;
    }
    if (enters) {
      // Not again and again while the key is held.
      if (event is KeyDownEvent) _choose(_active, byKey: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _close(byKey: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab) {
      _close(byKey: true);
      // The next field is counted from this one, not from the search box.
      if (widget._typesInField) return KeyEventResult.ignored;
      keyboard.isShiftPressed ? _field.previousFocus() : _field.nextFocus();
      return KeyEventResult.handled;
    }
    if (edits) return KeyEventResult.ignored;
    final (from, step) = switch (key) {
      LogicalKeyboardKey.arrowDown => (_active, 1),
      LogicalKeyboardKey.arrowUp => (_active, -1),
      LogicalKeyboardKey.home => (-1, 1),
      LogicalKeyboardKey.end => (-1, -1),
      _ => (0, 0),
    };
    if (step == 0) return KeyEventResult.ignored;
    setState(() => _active = stepEnabled(_enabled(_matches), from, step));
    _reveal();
    return KeyEventResult.handled;
  }

  Widget _buildPanel(BuildContext context, RefractionComboboxStyle? style) {
    final look = MenuLook.of(context);
    final matches = _matches;
    _rowExtent = choiceRowExtent(context);
    _room = look.padding;
    return PickerListSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget._typesInField)
            PaletteField(
              controller: _text,
              focusNode: _search,
              placeholder: widget.searchPlaceholder,
              hasIcon: false,
              style: RefractionCommandStyle(
                fieldHeight: look.touch
                    ? look.theme.controlHeightLg
                    : look.theme.controlHeightMd,
                placeholderColor: style?.placeholderColor,
              ),
              onChanged: _onTyped,
              onEditingComplete: _onAction,
            ),
          if (matches.isEmpty)
            MenuEmpty(widget.emptyText, color: style?.emptyColor)
          else
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: _maxListHeight),
                child: ListView.builder(
                  controller: _scroll,
                  shrinkWrap: true,
                  padding: _room,
                  itemExtent: _rowExtent,
                  itemCount: matches.length,
                  itemBuilder: (context, index) => _row(matches[index], index),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(RefractionComboboxItem<T> item, int index) {
    final chosen = item.value == _value;
    final active = index == _active;
    return ChoiceRow(
      chosen: chosen,
      active: active,
      enabled: !item.disabled,
      onTap: () => _choose(index),
      onPointed: () {
        if (index != _active) setState(() => _active = index);
      },
      child: ChoiceLabel(
        item.label,
        chosen: chosen,
        oneLine: true,
        active: active,
        query: widget.marksMatches ? _text.text : '',
        leading: item.leading,
      ),
    );
  }

  RefractionInputSize get _inputSize => switch (widget.size) {
    RefractionComboboxSize.sm => RefractionInputSize.sm,
    RefractionComboboxSize.defaultSize => RefractionInputSize.defaultSize,
    RefractionComboboxSize.lg => RefractionInputSize.lg,
  };

  /// The button that opens the list.
  Widget _trigger(RefractionComboboxStyle? style) {
    final data = context.refractionTheme;
    final chosen = _chosen;
    return SelectTrigger(
      style: style,
      focusNode: _field,
      semanticLabel: widget.semanticLabel,
      onPressed: widget.disabled ? null : _toggle,
      open: _panel.isShowing,
      empty: chosen == null,
      dimmed: widget.disabled,
      disabledOpacity: style?.disabledOpacity,
      invalid: widget.invalid,
      invalidColor: style?.invalidColor,
      ringed: _keyed,
      semanticValue: chosen?.label ?? widget.placeholder,
      height: _inputSize.heightIn(data),
      textStyle: _inputSize.textIn(data),
      child: Text(chosen?.label ?? widget.placeholder),
    );
  }

  /// The field to type in, with the look of the button.
  Widget _typed(RefractionComboboxStyle? style) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final text = fieldText(
      _inputSize.textIn(data).merge(style?.textStyle),
    ).copyWith(color: style?.foreground ?? colors.foreground);
    return ListenableBuilder(
      listenable: _field,
      builder: (context, child) => FieldFrame(
        focused: _field.hasFocus || _panel.isShowing,
        disabled: widget.disabled,
        disabledOpacity: style?.disabledOpacity,
        // The arrow and the room around the text are part of the field.
        onTap: () => _field.hasFocus ? _toggle() : _open(byKey: false),
        stateColor: widget.invalid || FieldStatus.invalidOf(context)
            ? style?.invalidColor ?? colors.destructiveText
            : null,
        background: style?.background,
        borderColor: style?.borderColor,
        hoverBorderColor: style?.hoverBorderColor,
        focusRingColor: style?.focusRingColor,
        borderWidth: style?.borderWidth,
        borderRadius: style?.borderRadius,
        minHeight: style?.height ?? _inputSize.heightIn(data),
        padding:
            style?.padding ??
            EdgeInsets.symmetric(
              horizontal: data.spacingMd,
              vertical: data.spacingXs,
            ),
        shadow: style?.shadow ?? fieldShadow(data),
        child: child!,
      ),
      child: Row(
        spacing: data.spacingSm,
        children: [
          Expanded(
            child: RefractionFieldControl(
              label: widget.semanticLabel,
              invalid: widget.invalid,
              child: Semantics(
                expanded: _panel.isShowing,
                child: TextField(
                  controller: _text,
                  focusNode: _field,
                  enabled: !widget.disabled,
                  autocorrect: false,
                  enableSuggestions: false,
                  style: text,
                  cursorColor: colors.primary,
                  decoration: InputDecoration.collapsed(
                    hintText: widget.placeholder,
                    hintStyle: text.copyWith(
                      color: style?.placeholderColor ?? colors.placeholder,
                    ),
                  ).copyWith(isDense: true, hintMaxLines: 1),
                  onTap: () => _open(byKey: false),
                  onChanged: _onTyped,
                  onEditingComplete: _onAction,
                ),
              ),
            ),
          ),
          RefractionIcon(
            RefractionIcons.chevronDown,
            size: 16,
            color: style?.iconColor ?? colors.mutedForeground,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = correctedStyle(
      context,
      widget.style,
      (style) => style.of(widget.size),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKey,
      onFocusChange: _onFocusChange,
      // A press on the field or a row is not one outside the search box, which
      // would take the focus away.
      child: TextFieldTapRegion(
        child: TapRegion(
          groupId: this,
          onTapOutside: (_) => _close(),
          child: MenuStyleScope(
            style: style?.menu,
            child: Builder(
              builder: (context) => ChoiceListAnchor(
                controller: _panel,
                maxHeight: _maxPanelHeight,
                // As wide as the longest label asks for, so that none is cut
                // where the window has the room.
                minWidth: _panel.isShowing
                    ? math.max(
                        _minPanelWidth,
                        choiceListWidth(context, [
                          for (final item in _matches)
                            (
                              label: item.label,
                              leading: item.leading != null,
                              chosen: item.value == _value,
                            ),
                        ]),
                      )
                    : _minPanelWidth,
                align: widget.align,
                gap: widget.sideOffset ?? context.refractionTheme.spacingXs,
                listBuilder: (_) => TextFieldTapRegion(
                  child: TapRegion(
                    groupId: this,
                    child: Builder(
                      builder: (context) => _buildPanel(context, style),
                    ),
                  ),
                ),
                child: widget._typesInField ? _typed(style) : _trigger(style),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
