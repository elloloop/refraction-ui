import 'dart:math' as math;
import 'dart:ui' show SemanticsInputType, SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../components/command.dart';
import '../components/dropdown_menu.dart';
import '../components/popover.dart';
import '../theme/refraction_component_style.dart';
import 'announce.dart';
import 'field_text.dart';
import 'menu_look.dart';
import 'multi_combobox_logic.dart';
import 'line_icons.dart';

/// The width of the line below the field of a palette.
const _lineWidth = 1.0;

/// What a screen reader calls the list of a palette.
const paletteListLabel = 'Command suggestions';

/// The list of a palette, as a screen reader hears it.
class PaletteList extends StatelessWidget {
  const PaletteList({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    role: SemanticsRole.list,
    label: label,
    container: true,
    explicitChildNodes: true,
    child: child,
  );
}

/// The rows of one group under its heading, which names them.
class PaletteGroup extends StatelessWidget {
  const PaletteGroup({
    super.key,
    required this.heading,
    required this.padding,
    required this.children,
  });

  /// Empty for rows without one.
  final String heading;

  /// The room around the group.
  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Semantics(
    role: SemanticsRole.list,
    label: heading.isEmpty ? null : heading,
    container: true,
    explicitChildNodes: true,
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Said by the group.
          if (heading.isNotEmpty) ExcludeSemantics(child: MenuHeading(heading)),
          ...children,
        ],
      ),
    ),
  );
}

/// One row of a palette, as a screen reader hears it.
class PaletteOption extends StatelessWidget {
  const PaletteOption({
    super.key,
    required this.selected,
    required this.enabled,
    required this.child,
  });

  final bool selected;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    role: SemanticsRole.listItem,
    container: true,
    child: MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        child: child,
      ),
    ),
  );
}

/// Scrolls the list of a palette, and not the page around it, to [row]. The
/// [first] one brings its heading back with it. [room] is what stays free
/// above and below the row.
void revealPaletteRow(
  ScrollController scroll,
  GlobalKey row, {
  required bool first,
  required EdgeInsets room,
}) {
  final box = row.currentContext?.findRenderObject();
  if (box == null || !scroll.hasClients) return;
  final position = scroll.position;
  if (first) return position.jumpTo(0);
  final viewport = RenderAbstractViewport.of(box);
  final highest = viewport.getOffsetToReveal(box, 0).offset - room.top;
  final lowest = viewport.getOffsetToReveal(box, 1).offset + room.bottom;
  if (position.pixels > highest) {
    position.jumpTo(highest);
  } else if (position.pixels < lowest) {
    position.jumpTo(lowest.clamp(0, position.maxScrollExtent));
  }
}

/// The search field of a palette. Its icon, or without one its text, stands
/// above what the rows start with, and a line closes it. It has no ring: it is
/// the one place to type, the caret shows it has the focus, and the highlighted
/// row shows where the keys go.
class PaletteField extends StatelessWidget {
  const PaletteField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.placeholder,
    required this.style,
    this.label,
    this.autofocus = false,
    this.hasIcon = true,
    this.lineAddsHeight = false,
    this.enabled = true,
    this.onChanged,
    this.onEditingComplete,
    this.trailing,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String placeholder;

  /// A resolved one.
  final RefractionCommandStyle? style;

  /// What a screen reader calls it, instead of the placeholder.
  final String? label;
  final bool autofocus;

  /// Whether it can be typed in.
  final bool enabled;

  /// Whether a magnifying glass stands before the text.
  final bool hasIcon;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;

  /// Whether the line below comes on top of the height of the field, as in a
  /// command palette.
  final bool lineAddsHeight;

  /// After the text, such as a status.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    final colors = look.theme.colors;
    final text = fieldText(
      look.itemTextStyle
          .copyWith(color: look.foreground)
          .merge(style?.fieldTextStyle),
    );
    final Widget field = TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      autocorrect: false,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      style: text,
      cursorColor: colors.primary,
      decoration: InputDecoration.collapsed(
        hintText: placeholder,
        hintStyle: text.copyWith(
          color: style?.placeholderColor ?? colors.placeholder,
        ),
      ).copyWith(isDense: true, hintMaxLines: 1),
    );
    // A press beside the text is a press on the field.
    return TextFieldTapRegion(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? focusNode.requestFocus : null,
        child: MouseRegion(
          cursor: enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.forbidden,
          child: Container(
            constraints: BoxConstraints(
              minHeight:
                  (style?.fieldHeight ?? look.theme.controlHeightLg) +
                  (lineAddsHeight ? _lineWidth : 0),
            ),
            padding: EdgeInsets.only(
              left: look.padding.left + look.itemPadding.left,
              right: look.padding.right + look.itemPadding.right,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: look.separatorColor,
                  width: _lineWidth,
                ),
              ),
            ),
            child: Row(
              spacing: look.itemGap,
              children: [
                if (hasIcon)
                  ExcludeSemantics(
                    child: RefractionIcon(
                      RefractionIcons.commandSearch,
                      size: look.iconSize,
                      color: look.iconColor,
                    ),
                  ),
                Expanded(
                  child: Semantics(
                    label: label,
                    inputType: SemanticsInputType.search,
                    child: enabled
                        ? field
                        : Opacity(opacity: look.disabledOpacity, child: field),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The most that the list of a palette is high before it scrolls. Where all of
/// the palette has a limit, [whole], the list needs none of its own.
double paletteListHeight(
  BuildContext context,
  RefractionCommandStyle? style, {
  required double? whole,
}) {
  final window = MediaQuery.sizeOf(context).height;
  return whole == null
      ? math.min(style?.listHeight ?? 300, window / 2)
      : style?.listHeight ?? window;
}

/// A palette over a list of commands: [RefractionCommand] and
/// `RefractionCommandMenu`, which differ in what is a parameter here.
class CommandPalette extends StatefulWidget {
  const CommandPalette({
    super.key,
    required this.groups,
    required this.placeholder,
    required this.filter,
    required this.emptyLabel,
    required this.onOpenChanged,
    required this.showSeparators,
    required this.semanticLabel,
    this.maxHeight,
    required this.style,
    required this.menuStyle,
    required this.takesFocus,
    required this.lifted,
    this.query,
    this.onQueryChanged,
    this.enabled = true,
    this.autofocus = false,
  });

  final List<RefractionCommandGroup> groups;
  final String placeholder;

  /// Whether a value stays for what was typed.
  final RefractionCommandFilter? filter;
  final String emptyLabel;

  /// Called with false on Escape.
  final ValueChanged<bool>? onOpenChanged;
  final bool showSeparators;

  /// What a screen reader calls the field.
  final String? semanticLabel;

  /// The most it is high before its list scrolls, when it is not the list that
  /// has a limit.
  final double? maxHeight;
  final RefractionCommandStyle? style;
  final RefractionMenuStyle? menuStyle;

  /// Whether the keys are for it from the start.
  final bool takesFocus;

  /// Whether it has an edge and a shadow, as one that lies above the page. In
  /// a popover, which has both, it draws neither.
  final bool lifted;

  /// The text of the field, when the app keeps it.
  final String? query;

  /// Called with what was typed.
  final ValueChanged<String>? onQueryChanged;

  /// Whether the field can be typed in.
  final bool enabled;

  /// Whether the field takes the focus as it appears.
  final bool autofocus;

  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  late final _text = TextEditingController(text: widget.query);
  final _field = FocusNode();
  final _keys = FocusNode();
  final _scroll = ScrollController();

  /// On the highlighted row, to scroll to it.
  final _activeRow = GlobalKey();

  late String _query = widget.query ?? '';

  /// While the app's text goes into the field, during a build that shows it.
  bool _following = false;

  /// The place of the highlighted row, as long as that one can be chosen.
  int _active = 0;

  @override
  void initState() {
    super.initState();
    _text.addListener(_onText);
    if (!widget.takesFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // On a phone the focus of the field would open the keyboard over the
      // list, which may be all that is wanted.
      (MenuLook.of(context).touch ? _keys : _field).requestFocus();
    });
  }

  @override
  void didUpdateWidget(CommandPalette oldWidget) {
    super.didUpdateWidget(oldWidget);
    _followQuery();
    final count = _matches().fold(0, (sum, group) => sum + group.items.length);
    if (_active >= count) _active = count == 0 ? 0 : count - 1;
  }

  @override
  void dispose() {
    _text.dispose();
    _field.dispose();
    _keys.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Puts the app's text in the field, when it keeps one.
  void _followQuery() {
    final query = widget.query;
    if (query == null || query == _text.text) return;
    _following = true;
    _text.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _following = false;
  }

  /// What was typed stands only once an app that keeps the text has taken it.
  void _onTyped(String typed) {
    widget.onQueryChanged?.call(typed);
    if (widget.query == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(_followQuery);
    });
  }

  /// Also called when only the caret moves, which leaves the highlight alone.
  void _onText() {
    final query = _text.text;
    if (query == _query) return;
    _query = query;
    _active = 0;
    if (!_following) {
      setState(() {});
      _toTop();
    } else {
      // The list cannot move during the build that brought the text.
      WidgetsBinding.instance.addPostFrameCallback((_) => _toTop());
    }
  }

  void _toTop() {
    if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
  }

  bool _isKept(RefractionCommandItem item) {
    if (_query.isEmpty) return true;
    final value = item.value ?? item.label;
    return widget.filter?.call(value, _query) ??
        value.toLowerCase().contains(_query.toLowerCase());
  }

  List<RefractionCommandGroup> _matches() => [
    for (final group in widget.groups)
      if ([
            for (final item in group.items)
              if (_isKept(item)) item,
          ]
          case final items when items.isNotEmpty)
        RefractionCommandGroup(heading: group.heading, items: items),
  ];

  List<RefractionCommandItem> _items() => [
    for (final group in _matches()) ...group.items,
  ];

  static List<bool> _enabled(List<RefractionCommandItem> items) => [
    for (final item in items) !item.disabled,
  ];

  /// The highlighted row: the one that was gone to, or the first that can be
  /// chosen while that one cannot. -1 when none can.
  int _highlighted(List<RefractionCommandItem> items) =>
      _active < items.length && !items[_active].disabled
      ? _active
      : stepEnabled(_enabled(items), -1, 1);

  void _chooseActive() {
    final items = _items();
    final index = _highlighted(items);
    if (index >= 0) items[index].onSelected();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    // With a modifier, or while an input method composes, the key is the
    // field's.
    if (event is KeyUpEvent ||
        _text.value.composing.isValid ||
        keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final onOpenChanged = widget.onOpenChanged;
    if (event.logicalKey == LogicalKeyboardKey.escape &&
        onOpenChanged != null) {
      if (event is KeyDownEvent) onOpenChanged(false);
      return KeyEventResult.handled;
    }
    final items = _items();
    if (items.isEmpty) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(1, items);
      case LogicalKeyboardKey.arrowUp:
        _move(-1, items);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        // Held down, it chooses once.
        if (event is KeyDownEvent) _chooseActive();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _move(int by, List<RefractionCommandItem> items) {
    final enabled = _enabled(items);
    final next = stepEnabled(enabled, _highlighted(items), by);
    if (next < 0) return;
    setState(() => _active = next);
    // The focus stays in the field, so nothing else tells where the keys are.
    announce(context, items[next].label);
    final isFirst = next == stepEnabled(enabled, -1, 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      revealPaletteRow(
        _scroll,
        _activeRow,
        first: isFirst,
        room: MenuLook.of(context, widget.menuStyle).padding,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context, widget.menuStyle);
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final groups = _matches();
    // A popover has an edge and a shadow of its own.
    final bare =
        !widget.lifted ||
        context.findAncestorWidgetOfExactType<RefractionPopover>() != null;

    return MenuStyleScope(
      style: widget.menuStyle,
      child: Focus(
        focusNode: _keys,
        skipTraversal: true,
        onKeyEvent: _onKey,
        // A press on a row leaves the focus in the field.
        child: TextFieldTapRegion(
          child: Container(
            constraints: BoxConstraints(
              // One without a limit still has one, for a place without an end.
              maxHeight: widget.maxHeight ?? MediaQuery.sizeOf(context).height,
            ),
            clipBehavior: Clip.antiAlias,
            decoration: look.surface(
              lifted: !bare,
              edge: style?.borderWidth ?? (bare ? 0 : null),
              shade: style?.shadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PaletteField(
                  controller: _text,
                  focusNode: _field,
                  placeholder: widget.placeholder,
                  label: widget.semanticLabel,
                  lineAddsHeight: true,
                  style: style,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  onChanged: _onTyped,
                  // The keyboard's own action key on a phone.
                  onEditingComplete: _chooseActive,
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: paletteListHeight(
                        context,
                        style,
                        whole: widget.maxHeight,
                      ),
                    ),
                    child: PaletteList(
                      label: paletteListLabel,
                      child: SingleChildScrollView(
                        controller: _scroll,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: groups.isEmpty
                              ? [
                                  Semantics(
                                    liveRegion: true,
                                    child: MenuEmpty(
                                      widget.emptyLabel,
                                      color: style?.emptyForeground,
                                    ),
                                  ),
                                ]
                              : _rows(look, groups),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _rows(MenuLook look, List<RefractionCommandGroup> groups) {
    final highlighted = _highlighted([
      for (final group in groups) ...group.items,
    ]);
    var index = 0;
    return [
      for (final (place, group) in groups.indexed) ...[
        if (widget.showSeparators && place > 0 && _query.isEmpty)
          Divider(height: 1, thickness: 1, color: look.separatorColor),
        PaletteGroup(
          heading: group.heading,
          padding: look.padding,
          children: [
            for (final item in group.items)
              _row(item, index, active: index++ == highlighted),
          ],
        ),
      ],
    ];
  }

  Widget _row(RefractionCommandItem item, int index, {required bool active}) {
    return PaletteOption(
      key: active ? _activeRow : null,
      selected: active,
      enabled: !item.disabled,
      child: MouseRegion(
        // Not when it enters: a list that scrolls by the keys passes under a
        // pointer that lies still.
        onHover: active || item.disabled
            ? null
            : (_) => setState(() => _active = index),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: item.disabled ? null : item.onSelected,
          child: MenuRow(
            icon: item.icon,
            shortcut: item.shortcut,
            active: active,
            disabled: item.disabled,
            child: Text(item.label),
          ),
        ),
      ),
    );
  }
}
