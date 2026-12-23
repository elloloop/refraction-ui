import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import '../internal/anchored_panel.dart';
import '../internal/multi_combobox_logic.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
import 'field.dart';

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
/// Give [value] to hold the selection yourself. For a search on a server,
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

  /// The focus of the text field.
  final FocusNode? focusNode;

  /// The words the widget supplies.
  final RefractionMultiComboboxMessages messages;

  /// Creates a multi-select combobox.
  const RefractionMultiCombobox({
    super.key,
    required this.options,
    this.value,
    this.defaultValue = const [],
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
    this.focusNode,
    this.messages = const RefractionMultiComboboxMessages(),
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
  static const _maxPanelHeight = 288.0;

  final _panel = OverlayPortalController();
  final _scroll = ScrollController();
  late final _text = TextEditingController(text: widget.query);
  FocusNode? _ownFocus;
  late List<RefractionMultiComboboxOption> _ownValue = widget.defaultValue;

  /// The row last moved to, kept while the choices change under it.
  RefractionMultiComboboxOption? _active;
  bool _activeIsCreate = false;
  double _rowExtent = 44;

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
    revealRow(_scroll, next, _rowExtent);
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
            keyboard.isAltPressed)) {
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
      _choose(items[active]);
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

  Widget _chip(RefractionMultiComboboxOption option) {
    final theme = context.refractionTheme;
    final name = widget.messages.remove(option.label);
    // The chip is drawn shorter than it is, so that the button beside the
    // name is large enough for a finger.
    return Stack(
      children: [
        Positioned.fill(
          top: 8,
          bottom: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.muted,
              borderRadius: BorderRadius.circular(theme.radiusSm),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  option.label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(
                    fontSize: 14,
                    color: theme.colors.foreground,
                  ),
                ),
              ),
              Pressable(
                onPressed: widget.enabled ? () => _remove(option) : null,
                builder: (context, hovered, focused) => Semantics(
                  label: name,
                  child: SizedBox(
                    width: 36,
                    height: 44,
                    child: Center(
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: hovered ? theme.colors.accent : null,
                          borderRadius: BorderRadius.circular(theme.radiusSm),
                          border: focused
                              ? Border.all(color: theme.colors.ring, width: 2)
                              : null,
                        ),
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.close,
                            size: 14,
                            color: theme.colors.mutedForeground,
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

  Widget _field() {
    final theme = context.refractionTheme;
    final style = theme.textStyle.copyWith(
      fontSize: 14,
      color: theme.colors.foreground,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: widget.enabled
          ? () {
              _focus.requestFocus();
              _show();
            }
          : null,
      child: ListenableBuilder(
        listenable: _focus,
        builder: (context, child) => Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: theme.colors.background,
            borderRadius: BorderRadius.circular(theme.radiusMd),
            border: Border.all(color: theme.colors.input),
          ),
          // Always there: adding it on focus would rebuild the text field.
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(theme.radiusMd),
            border: Border.all(
              color: _focus.hasFocus ? theme.colors.ring : Colors.transparent,
              width: 2,
            ),
          ),
          // Not the Container's own alignment, which fills all the height.
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: child,
          ),
        ),
        child: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (_value.isNotEmpty)
              Semantics(
                container: true,
                explicitChildNodes: true,
                label: widget.messages.selectedListLabel,
                child: Wrap(
                  spacing: 6,
                  children: [for (final option in _value) _chip(option)],
                ),
              ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 96, minHeight: 36),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: IntrinsicWidth(
                  child: RefractionFieldControl(
                    label: widget.semanticLabel,
                    child: Semantics(
                      expanded: _open,
                      child: TextField(
                        controller: _text,
                        focusNode: _focus,
                        enabled: widget.enabled,
                        autocorrect: false,
                        enableSuggestions: false,
                        style: style,
                        cursorColor: theme.colors.foreground,
                        decoration: InputDecoration.collapsed(
                          hintText: widget.placeholder,
                          hintStyle: style.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                        onTap: _show,
                        onChanged: (query) {
                          _show();
                          _setQuery(query);
                        },
                        // A keyboard on screen has no Enter key to read; its
                        // action key chooses, and the field keeps the focus.
                        onEditingComplete: () {
                          final items = _items();
                          final active = _activeIndex(items);
                          if (_open && active >= 0) _choose(items[active]);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _status(String text, {Widget? leading}) {
    final theme = context.refractionTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 8)],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textStyle.copyWith(
                fontSize: 14,
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(_Item item, bool active) {
    final theme = context.refractionTheme;
    final option = item.option;
    final color = active
        ? theme.colors.accentForeground
        : theme.colors.popoverForeground;
    return MouseRegion(
      onHover: (_) {
        if (item.enabled && !active) setState(() => _setActive(item));
      },
      child: MergeSemantics(
        child: Semantics(
          button: true,
          enabled: item.enabled,
          selected: item.selected,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _choose(item),
            child: Opacity(
              opacity: item.enabled ? 1 : 0.5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: active ? theme.colors.accent : null,
                  borderRadius: BorderRadius.circular(theme.radiusSm),
                ),
                child: Row(
                  children: [
                    if (option == null) ...[
                      ExcludeSemantics(
                        child: Icon(Icons.add, size: 16, color: color),
                      ),
                      const SizedBox(width: 8),
                    ] else if (option.leading != null) ...[
                      ExcludeSemantics(child: option.leading),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        option?.label ??
                            widget.messages.create(_text.text.trim()),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle.copyWith(
                          fontSize: 14,
                          color: color,
                        ),
                      ),
                    ),
                    if (item.selected)
                      ExcludeSemantics(
                        child: Icon(Icons.check, size: 16, color: color),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context) {
    final theme = this.context.refractionTheme;
    final items = _items();
    final active = _activeIndex(items);
    final messages = widget.messages;
    // Rows are one height, so that the active one can be scrolled to.
    _rowExtent = math.max(
      44,
      MediaQuery.textScalerOf(this.context).scale(14) * 1.5 + 12,
    );

    return TextFieldTapRegion(
      child: TapRegion(
        groupId: this,
        child: PanelSurface(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_full) _status(messages.maxReached(widget.max!)),
              if (items.isNotEmpty)
                Flexible(
                  child: ListView.builder(
                    controller: _scroll,
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(4),
                    itemExtent: _rowExtent,
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _row(items[index], index == active),
                  ),
                ),
              if (widget.loading)
                _status(
                  messages.loading,
                  leading: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colors.mutedForeground,
                      // Holds still when motion is turned off.
                      value:
                          MediaQuery.maybeDisableAnimationsOf(this.context) ??
                              false
                          ? 0.75
                          : null,
                    ),
                  ),
                )
              else if (items.isEmpty)
                _status(messages.empty),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            panelBuilder: _buildPanel,
            child: Opacity(opacity: widget.enabled ? 1 : 0.5, child: _field()),
          ),
        ),
      ),
    );
  }
}
