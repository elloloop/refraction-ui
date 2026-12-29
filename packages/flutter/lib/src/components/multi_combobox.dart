import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../internal/anchored_panel.dart';
import '../internal/field_frame.dart';
import '../internal/field_status.dart';
import '../internal/field_text.dart';
import '../internal/focus_ring.dart';
import '../internal/grouped_wrap.dart';
import '../internal/menu_look.dart';
import '../internal/multi_combobox_logic.dart';
import '../internal/picker_surface.dart';
import '../internal/pressable.dart';
import '../internal/select_field.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'dropdown_menu.dart';
import 'field.dart';
import '../internal/line_icons.dart';
import '../internal/line_icon_spin.dart';

/// One choice of a [RefractionMultiCombobox].
@immutable
class RefractionMultiComboboxOption {
  /// What tells this choice from the others. The selection is compared by it.
  final String value;

  /// The text shown, searched and announced.
  final String label;

  /// Shown before the label in the list, such as an avatar. Decoration only.
  final Widget? leading;

  /// Whether it is shown but cannot be chosen.
  final bool disabled;

  /// Creates a choice.
  const RefractionMultiComboboxOption({
    required this.value,
    required this.label,
    this.leading,
    this.disabled = false,
  });

  @override
  bool operator ==(Object other) =>
      other is RefractionMultiComboboxOption && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// The words a [RefractionMultiCombobox] supplies itself.
class RefractionMultiComboboxMessages {
  /// The name of the button that removes a chosen one.
  final String Function(String label) remove;

  /// The row that adds what was typed.
  final String Function(String query) create;

  /// Shown while choices are on their way.
  final String loading;

  /// Shown when nothing matches.
  final String empty;

  /// Shown and announced when no more can be chosen.
  final String Function(int max) maxReached;

  /// Announced after one is chosen.
  final String Function(String label, int count) added;

  /// Announced after one is removed.
  final String Function(String label, int count) removed;

  /// Announced after any other change of the selection.
  final String Function(int count) selectedCount;

  /// The name of the group of chosen ones.
  final String selectedListLabel;

  static String _remove(String label) => 'Remove $label';
  static String _create(String query) => 'Create "$query"';
  static String _maxReached(int max) => 'Maximum of $max selected';
  static String _added(String label, int count) =>
      '$label added. $count selected.';
  static String _removed(String label, int count) =>
      '$label removed. $count selected.';
  static String _selectedCount(int count) => '$count selected.';

  /// Creates the words, in English unless given.
  const RefractionMultiComboboxMessages({
    this.remove = _remove,
    this.create = _create,
    this.loading = 'Loading…',
    this.empty = 'No results',
    this.maxReached = _maxReached,
    this.added = _added,
    this.removed = _removed,
    this.selectedCount = _selectedCount,
    this.selectedListLabel = 'Selected',
  });
}

/// The look of a [RefractionMultiCombobox], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionMultiComboboxStyle
    extends RefractionComponentStyle<RefractionMultiComboboxStyle>
    implements SelectFieldStyle {
  /// The fill of the field.
  @override
  final Color? background;

  /// The typed text.
  @override
  final Color? foreground;

  /// The words shown while nothing is typed.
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

  /// The ring while the field has the focus.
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

  /// The fill of a chosen one in the field.
  final Color? chipBackground;

  /// The name of a chosen one in the field.
  final Color? chipForeground;

  /// The corners of a chosen one in the field.
  final BorderRadius? chipBorderRadius;

  /// The list, before the theme's menu style.
  @override
  final RefractionMenuStyle? menu;

  /// The lines about the list: that nothing matches, that choices are on their
  /// way, and that no more can be chosen.
  final Color? emptyColor;

  /// How much shows of a field that is disabled, from 0 to 1.
  final double? disabledOpacity;

  /// Creates a style. Everything is optional.
  const RefractionMultiComboboxStyle({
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
    this.chipBackground,
    this.chipForeground,
    this.chipBorderRadius,
    this.menu,
    this.emptyColor,
    this.disabledOpacity,
  });

  @override
  RefractionMultiComboboxStyle merge(RefractionMultiComboboxStyle? other) {
    if (other == null) return this;
    return RefractionMultiComboboxStyle(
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
      chipBackground: chipBackground ?? other.chipBackground,
      chipForeground: chipForeground ?? other.chipForeground,
      chipBorderRadius: chipBorderRadius ?? other.chipBorderRadius,
      menu: menu?.merge(other.menu) ?? other.menu,
      emptyColor: emptyColor ?? other.emptyColor,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
    );
  }
}

/// A field to pick several choices from a searchable list.
///
/// The chosen ones show as chips in the field. Down and Up open the list and
/// move in it, Enter chooses or drops the row, Escape closes the list and then
/// clears the text, and Backspace in an empty field removes the last chip.
///
/// ```dart
/// RefractionMultiCombobox(
///   semanticLabel: 'Reviewers',
///   placeholder: 'Add people',
///   options: const [
///     RefractionMultiComboboxOption(value: 'ada', label: 'Ada Lovelace'),
///     RefractionMultiComboboxOption(value: 'alan', label: 'Alan Turing'),
///   ],
///   onChanged: (people) {},
/// )
/// ```
///
/// Give [value] to hold the selection yourself, or [initialValue] for what is
/// chosen at first. For a search on a server,
/// follow [onQueryChanged], pass the results as [options] with [loading], and
/// set [filtersOptions] to false.
///
/// See also:
///
///  * [RefractionCombobox], which picks one.
class RefractionMultiCombobox extends StatefulWidget {
  /// The choices to offer.
  final List<RefractionMultiComboboxOption> options;

  /// The chosen ones, when the caller holds them.
  final List<RefractionMultiComboboxOption>? value;

  /// The chosen ones at the start, when [value] is not given.
  final List<RefractionMultiComboboxOption>? initialValue;

  /// The old name of [initialValue].
  @Deprecated('Use initialValue')
  final List<RefractionMultiComboboxOption> defaultValue;

  /// Called with the chosen ones after each change.
  final ValueChanged<List<RefractionMultiComboboxOption>>? onChanged;

  /// The typed text, when the caller holds it.
  final String? query;

  /// Called on every change of the typed text.
  final ValueChanged<String>? onQueryChanged;

  /// Whether the typed text narrows [options]. Turn it off when they come
  /// already searched.
  final bool filtersOptions;

  /// How a choice is matched, instead of looking for the text in its label.
  final bool Function(RefractionMultiComboboxOption option, String query)?
  filter;

  /// Whether choices are on their way.
  final bool loading;

  /// Offers a row that adds what was typed. Return the new choice to have it
  /// chosen, or null to deal with it yourself.
  final RefractionMultiComboboxOption? Function(String query)? onCreate;

  /// The most that can be chosen.
  final int? max;

  /// Shown in the field while nothing is typed.
  final String? placeholder;

  /// The name for a screen reader, when no [RefractionField] around it has one.
  final String? semanticLabel;

  /// Turns the whole field off.
  final bool enabled;

  /// Whether the choice is wrong, or missing: the outline and the ring say so,
  /// and so does a screen reader. It is also while the [RefractionField] around it
  /// has an error.
  final bool invalid;

  /// The focus of the text field.
  final FocusNode? focusNode;

  /// The words the widget supplies.
  final RefractionMultiComboboxMessages messages;

  /// The look of this one field, before the theme's own style.
  final RefractionMultiComboboxStyle? style;

  /// Creates a multi-select combobox.
  const RefractionMultiCombobox({
    super.key,
    required this.options,
    this.value,
    this.initialValue,
    @Deprecated('Use initialValue') this.defaultValue = const [],
    this.onChanged,
    this.query,
    this.onQueryChanged,
    this.filtersOptions = true,
    this.filter,
    this.loading = false,
    this.onCreate,
    this.max,
    this.placeholder,
    this.semanticLabel,
    this.enabled = true,
    this.invalid = false,
    this.focusNode,
    this.messages = const RefractionMultiComboboxMessages(),
    this.style,
  }) : assert(max == null || max >= 0, 'max must not be negative');

  @override
  State<RefractionMultiCombobox> createState() =>
      _RefractionMultiComboboxState();
}

/// A row of the list: a choice, or the one that creates from the text.
class _Item {
  final RefractionMultiComboboxOption? option;
  final bool selected;
  final bool enabled;

  const _Item(this.option, {required this.selected, required this.enabled});
}

class _RefractionMultiComboboxState extends State<RefractionMultiCombobox> {
  static const _maxPanelHeight = 384.0;

  /// The least width of the panel, beside a narrow field.
  static const _minPanelWidth = 160.0;

  /// The least height of a chip.
  static const _chipHeight = 24.0;

  /// The room beside and between the chips, and between their lines.
  static const _chipGap = 6.0;

  final _panel = OverlayPortalController();
  final _scroll = ScrollController();
  late final _text = TextEditingController(text: widget.query);
  FocusNode? _ownFocus;
  late List<RefractionMultiComboboxOption> _ownValue =
      widget.initialValue ??
      // ignore: deprecated_member_use_from_same_package
      widget.defaultValue;

  /// The row last moved to, kept while the choices change under it.
  RefractionMultiComboboxOption? _active;
  bool _activeIsCreate = false;
  double _rowExtent = 0;
  EdgeInsets _room = EdgeInsets.zero;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  List<RefractionMultiComboboxOption> get _value => widget.value ?? _ownValue;

  bool get _open => _panel.isShowing;

  bool get _full => widget.max != null && _value.length >= widget.max!;

  @override
  void didUpdateWidget(RefractionMultiCombobox oldWidget) {
    super.didUpdateWidget(oldWidget);
    final query = widget.query;
    if (query != null && query != _text.text) {
      _text.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }
    final before = oldWidget.value;
    final after = widget.value;
    if (before != null && after != null) _announceChange(before, after);
    // Hiding marks the overlay for a rebuild, which cannot be done here.
    if (!widget.enabled && _open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  List<_Item> _items() {
    final query = _text.text;
    final matches =
        widget.filter ?? (option, q) => queryMatches(option.label, q);
    final full = _full;
    final items = [
      for (final option in widget.options)
        if (!widget.filtersOptions || matches(option, query))
          _Item(
            option,
            selected: _value.contains(option),
            enabled: !option.disabled && (!full || _value.contains(option)),
          ),
    ];
    if (widget.onCreate != null &&
        offersCreate(query, [
          for (final option in widget.options) option.label,
          for (final option in _value) option.label,
        ])) {
      items.add(_Item(null, selected: false, enabled: !full));
    }
    return items;
  }

  int _activeIndex(List<_Item> items) {
    final kept = items.indexWhere(
      (item) =>
          item.enabled &&
          (_activeIsCreate
              ? item.option == null
              : _active != null && item.option == _active),
    );
    return kept >= 0 ? kept : items.indexWhere((item) => item.enabled);
  }

  void _setActive(_Item? item) {
    _active = item?.option;
    _activeIsCreate = item != null && item.option == null;
  }

  void _move(List<_Item> items, int from, int step) {
    final next = stepEnabled(
      [for (final item in items) item.enabled],
      from,
      step,
    );
    if (next < 0) return;
    setState(() => _setActive(items[next]));
    revealRow(_scroll, next, _rowExtent, padding: _room);
  }

  void _show() {
    if (!widget.enabled || _open) return;
    setState(() {
      _setActive(null);
      _panel.show();
    });
  }

  void _close() {
    if (!_open) return;
    setState(_panel.hide);
  }

  void _setQuery(String query) {
    if (_text.text != query) _text.text = query;
    widget.onQueryChanged?.call(query);
    setState(() => _setActive(null));
  }

  void _announce(String message) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  void _announceChange(
    List<RefractionMultiComboboxOption> before,
    List<RefractionMultiComboboxOption> after,
  ) {
    final added = [
      for (final option in after)
        if (!before.contains(option)) option,
    ];
    final removed = [
      for (final option in before)
        if (!after.contains(option)) option,
    ];
    final messages = widget.messages;
    final count = after.length;
    if (added.length == 1 && removed.isEmpty) {
      _announce(messages.added(added.single.label, count));
    } else if (removed.length == 1 && added.isEmpty) {
      _announce(messages.removed(removed.single.label, count));
    } else if (added.isNotEmpty || removed.isNotEmpty) {
      _announce(messages.selectedCount(count));
    }
  }

  void _commit(List<RefractionMultiComboboxOption> next) {
    if (widget.value == null) {
      _announceChange(_ownValue, next);
      setState(() => _ownValue = next);
    }
    widget.onChanged?.call(next);
  }

  void _remove(RefractionMultiComboboxOption option) {
    _commit([
      for (final chosen in _value)
        if (chosen != option) chosen,
    ]);
    _focus.requestFocus();
  }

  void _choose(_Item item) {
    if (!item.enabled) {
      if (_full && !item.selected) {
        _announce(widget.messages.maxReached(widget.max!));
      }
      return;
    }
    final option = item.option ?? widget.onCreate!(_text.text.trim());
    if (option != null) {
      if (_value.contains(option)) {
        _remove(option);
      } else if (!option.disabled && !_full) {
        _commit([..._value, option]);
      }
    }
    if (_text.text.isNotEmpty) _setQuery('');
    _focus.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    // While an input method is composing, the keys are its own.
    if (event is KeyUpEvent ||
        !widget.enabled ||
        !_focus.hasPrimaryFocus ||
        _text.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    // With a modifier a cursor key moves or selects in the text.
    if ((key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp ||
            key == LogicalKeyboardKey.home ||
            key == LogicalKeyboardKey.end) &&
        (keyboard.isShiftPressed ||
            keyboard.isControlPressed ||
            keyboard.isMetaPressed ||
            // Alt and an arrow open a list everywhere.
            _open && keyboard.isAltPressed)) {
      return KeyEventResult.ignored;
    }
    final items = _items();
    final active = _activeIndex(items);
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      final step = key == LogicalKeyboardKey.arrowDown ? 1 : -1;
      if (_open) {
        _move(items, active, step);
      } else {
        _show();
        // Once the list is there to be scrolled.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _move(_items(), -1, step);
        });
      }
    } else if (_open &&
        (key == LogicalKeyboardKey.home || key == LogicalKeyboardKey.end)) {
      _move(items, -1, key == LogicalKeyboardKey.home ? 1 : -1);
    } else if (_open &&
        active >= 0 &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.numpadEnter)) {
      // Not again and again while the key is held.
      if (event is KeyDownEvent) _choose(items[active]);
    } else if (key == LogicalKeyboardKey.escape &&
        (_open || _text.text.isNotEmpty)) {
      _open ? _close() : _setQuery('');
    } else if (key == LogicalKeyboardKey.backspace &&
        _text.text.isEmpty &&
        _value.isNotEmpty) {
      _remove(_value.last);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _chip(
    RefractionMultiComboboxOption option,
    RefractionMultiComboboxStyle? style, {
    required TextStyle textStyle,
    required double height,
    required double line,
  }) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final radius =
        style?.chipBorderRadius ??
        BorderRadius.circular(math.max(0, data.radiusSm - 2));
    final ink = style?.chipForeground ?? colors.foreground;
    final inset = (line - height) / 2;
    // The chip is drawn shorter than it is, so that the button beside the
    // name is large enough for a finger.
    return Stack(
      children: [
        Positioned.fill(
          top: inset,
          bottom: inset,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: style?.chipBackground ?? colors.muted,
              borderRadius: radius,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: _chipGap),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(color: ink),
                ),
              ),
              Pressable(
                onPressed: widget.enabled ? () => _remove(option) : null,
                builder: (context, hovered, focused) => Semantics(
                  label: widget.messages.remove(option.label),
                  child: SizedBox(
                    width: _chipHeight,
                    height: line,
                    child: Center(
                      child: Container(
                        width: _chipHeight - 4,
                        height: _chipHeight - 4,
                        decoration: BoxDecoration(
                          color: hovered ? ink.withValues(alpha: 0.1) : null,
                          borderRadius: radius,
                        ),
                        foregroundDecoration: focusRing(
                          shown: focused,
                          color: style?.focusRingColor ?? colors.ring,
                          width: data.focusRingWidth,
                          borderRadius: radius,
                          gap: 0,
                        ),
                        child: ExcludeSemantics(
                          child: RefractionIcon(
                            RefractionIcons.close,
                            size: 14,
                            color: hovered
                                ? ink
                                : style?.iconColor ??
                                      style?.chipForeground ??
                                      colors.mutedForeground,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(RefractionMultiComboboxStyle? style) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final textStyle = fieldText(
      data.resolvedTypography.body.merge(style?.textStyle),
    ).copyWith(color: style?.foreground ?? colors.foreground);
    final outline = style?.borderWidth ?? data.lineWidth;
    final height = style?.height ?? data.controlHeightMd;
    final chip = math.max(
      _chipHeight,
      MediaQuery.textScalerOf(context).scale(textStyle.fontSize ?? 14) *
              (textStyle.height ?? 1.5) +
          2,
    );
    final touch = MenuLook.of(context).touch && _value.isNotEmpty;
    // For a finger the lines are higher.
    final line = math.max(touch ? data.controlHeightLg : 0.0, chip + _chipGap);
    // Above the first line and below the last the room is that between them, as
    // far as one line of chips leaves the field as high as an input.
    final around = ((height - outline * 2 - line) / 2).clamp(0.0, _chipGap / 2);
    // As wide as there is room for, like an input, and no narrower when little
    // is chosen.
    return _FillWidth(
      child: ListenableBuilder(
        listenable: _focus,
        builder: (context, child) => FieldFrame(
          focused: _focus.hasFocus,
          disabled: !widget.enabled,
          disabledOpacity: style?.disabledOpacity,
          stateColor: widget.invalid || FieldStatus.invalidOf(context)
              ? style?.invalidColor ?? colors.destructiveText
              : null,
          onTap: () {
            _focus.requestFocus();
            _show();
          },
          background: style?.background,
          borderColor: style?.borderColor,
          hoverBorderColor: style?.hoverBorderColor,
          focusRingColor: style?.focusRingColor,
          borderWidth: style?.borderWidth,
          borderRadius: style?.borderRadius,
          minHeight: height,
          // With the room inside a chip, all text starts where an input's does.
          padding:
              style?.padding ??
              EdgeInsets.symmetric(
                horizontal: data.spacingMd - _chipGap,
                vertical: around,
              ),
          shadow: style?.shadow ?? fieldShadow(data),
          child: child!,
        ),
        child: GroupedWrap(
          label: widget.messages.selectedListLabel,
          spacing: _chipGap,
          // In the middle of a field that is higher than its lines.
          runAlignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          grouped: [
            for (final option in _value)
              _chip(
                option,
                style,
                textStyle: textStyle,
                height: chip,
                line: line,
              ),
          ],
          // As wide as its text, so that it stays beside the chips while there is
          // room.
          last: ConstrainedBox(
            constraints: BoxConstraints(minWidth: 32, minHeight: line),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              heightFactor: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _chipGap),
                child: IntrinsicWidth(child: _input(style, textStyle)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _input(RefractionMultiComboboxStyle? style, TextStyle textStyle) {
    final colors = context.refractionTheme.colors;
    return RefractionFieldControl(
      label: widget.semanticLabel,
      invalid: widget.invalid,
      child: Semantics(
        expanded: _open,
        child: TextField(
          controller: _text,
          focusNode: _focus,
          enabled: widget.enabled,
          autocorrect: false,
          enableSuggestions: false,
          style: textStyle,
          cursorColor: colors.primary,
          decoration: InputDecoration.collapsed(
            hintText: widget.placeholder,
            hintStyle: textStyle.copyWith(
              color: style?.placeholderColor ?? colors.placeholder,
            ),
          ),
          onTap: _show,
          onChanged: (query) {
            _show();
            _setQuery(query);
          },
          // A keyboard on screen has no Enter key to read; its action key
          // chooses, and the field keeps the focus.
          onEditingComplete: () {
            final items = _items();
            final active = _activeIndex(items);
            if (_open && active >= 0) _choose(items[active]);
          },
        ),
      ),
    );
  }

  Widget _row(_Item item, bool active) {
    final option = item.option;
    return ChoiceRow(
      chosen: item.selected,
      keepsCheckRoom: false,
      active: active,
      enabled: item.enabled,
      onTap: () => _choose(item),
      onPointed: () {
        if (!active) setState(() => _setActive(item));
      },
      child: ChoiceLabel(
        option?.label ?? widget.messages.create(_text.text.trim()),
        chosen: item.selected,
        weighted: false,
        oneLine: true,
        leading: option == null
            ? const RefractionIcon(RefractionIcons.plus)
            : option.leading,
      ),
    );
  }

  Widget _buildPanel(BuildContext context, Color? emptyColor) {
    final look = MenuLook.of(context);
    final items = _items();
    final rows = items.isNotEmpty;
    final active = _activeIndex(items);
    final messages = widget.messages;
    // Rows are one height, so that the active one can be scrolled to.
    _rowExtent = choiceRowExtent(context);
    _room = listRoom(look);
    return PickerListSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_full)
            MenuEmpty(
              messages.maxReached(widget.max!),
              color: emptyColor,
              top: rows ? 10 : null,
              bottom: rows ? 4 : null,
            ),
          if (rows)
            Flexible(
              child: ListView.builder(
                controller: _scroll,
                shrinkWrap: true,
                padding: _room,
                itemExtent: _rowExtent,
                itemCount: items.length,
                itemBuilder: (context, index) =>
                    _row(items[index], index == active),
              ),
            ),
          if (widget.loading)
            MenuEmpty(
              messages.loading,
              color: emptyColor,
              top: rows ? 4 : null,
              bottom: rows ? 10 : null,
              leading: SpinningLineIcon(
                RefractionIcons.loading,
                size: look.iconSize,
                color: emptyColor ?? look.iconColor,
              ),
            )
          else if (!rows)
            MenuEmpty(messages.empty, color: emptyColor),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKey,
      onFocusChange: (focused) {
        if (!focused) _close();
      },
      child: TextFieldTapRegion(
        child: TapRegion(
          groupId: this,
          onTapOutside: (_) => _close(),
          child: AnchoredPanel(
            controller: _panel,
            maxHeight: _maxPanelHeight,
            minWidth: _minPanelWidth,
            panelBuilder: (_) => TextFieldTapRegion(
              child: TapRegion(
                groupId: this,
                child: MenuStyleScope(
                  style: style?.menu,
                  child: Builder(
                    builder: (context) =>
                        _buildPanel(context, style?.emptyColor),
                  ),
                ),
              ),
            ),
            child: _field(style),
          ),
        ),
      ),
    );
  }
}

/// Makes its child as wide as the room it has. Where the width has no limit, as
/// in a row that scrolls sideways, the child keeps its own.
class _FillWidth extends SingleChildRenderObjectWidget {
  const _FillWidth({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillWidth();
}

class _RenderFillWidth extends RenderProxyBox {
  @override
  void performLayout() {
    child!.layout(
      constraints.hasBoundedWidth
          ? constraints.tighten(width: constraints.maxWidth)
          : constraints,
      parentUsesSize: true,
    );
    size = child!.size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => child!.getDryLayout(
    constraints.hasBoundedWidth
        ? constraints.tighten(width: constraints.maxWidth)
        : constraints,
  );
}
