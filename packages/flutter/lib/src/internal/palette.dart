import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../components/command.dart';
import '../components/dropdown_menu.dart';
import '../theme/refraction_component_style.dart';
import 'field_text.dart';
import 'menu_look.dart';

/// The search field of a palette. Its icon stands above the icons of the rows,
/// and a line closes it. It has no ring: it is the one place to type, the caret
/// shows it has the focus, and the highlighted row shows where the keys go.
class PaletteField extends StatelessWidget {
  const PaletteField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.placeholder,
    required this.style,
    this.label,
    this.autofocus = false,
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
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;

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
        onTap: focusNode.requestFocus,
        child: MouseRegion(
          cursor: SystemMouseCursors.text,
          child: Container(
            constraints: BoxConstraints(
              minHeight: style?.fieldHeight ?? look.theme.controlHeightLg,
            ),
            padding: EdgeInsets.only(
              left: look.padding.left + look.itemPadding.left,
              right: look.padding.right + look.itemPadding.right,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: look.separatorColor)),
            ),
            child: Row(
              spacing: look.itemGap,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.search,
                    size: look.iconSize,
                    color: look.iconColor,
                  ),
                ),
                Expanded(
                  child: label == null
                      ? field
                      : Semantics(label: label, child: field),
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

/// A palette over a list of commands: [RefractionCommand] and
/// `RefractionCommandMenu`, which differ in what is a parameter here.
class CommandPalette extends StatefulWidget {
  const CommandPalette({
    super.key,
    required this.groups,
    required this.placeholder,
    required this.maxHeight,
    required this.style,
    required this.menuStyle,
    required this.wraps,
    required this.takesFocus,
    required this.lifted,
  });

  final List<RefractionCommandGroup> groups;
  final String placeholder;

  /// The most it is high before its list scrolls.
  final double maxHeight;
  final RefractionCommandStyle? style;
  final RefractionMenuStyle? menuStyle;

  /// Whether the arrows go on at the other end of the list.
  final bool wraps;

  /// Whether the keys are for it from the start.
  final bool takesFocus;

  /// Whether it has a shadow.
  final bool lifted;

  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  final _text = TextEditingController();
  final _field = FocusNode();
  final _keys = FocusNode();
  final _scroll = ScrollController();

  /// On the highlighted row, to scroll to it.
  final _activeRow = GlobalKey();

  String _query = '';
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

  /// Also called when only the caret moves, which leaves the highlight alone.
  void _onText() {
    final query = _text.text.toLowerCase();
    if (query == _query) return;
    setState(() {
      _query = query;
      _active = 0;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  List<RefractionCommandGroup> _matches() => [
    for (final group in widget.groups)
      if ([
            for (final item in group.items)
              if (item.label.toLowerCase().contains(_query)) item,
          ]
          case final items when items.isNotEmpty)
        RefractionCommandGroup(heading: group.heading, items: items),
  ];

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
    final items = [for (final group in _matches()) ...group.items];
    if (items.isEmpty) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(1, items.length);
      case LogicalKeyboardKey.arrowUp:
        _move(-1, items.length);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        // Held down, it chooses once.
        if (event is KeyDownEvent && _active < items.length) {
          items[_active].onSelected();
        }
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _move(int by, int count) {
    setState(() {
      _active = widget.wraps
          ? (_active + by) % count
          : (_active + by).clamp(0, count - 1);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  /// Scrolls the list, and not the page around it, to the highlighted row.
  void _reveal() {
    final row = _activeRow.currentContext?.findRenderObject();
    if (row == null || !_scroll.hasClients) return;
    final position = _scroll.position;
    // The first one brings its heading back with it.
    if (_active == 0) return position.jumpTo(0);
    final room = MenuLook.of(context, widget.menuStyle).padding;
    final viewport = RenderAbstractViewport.of(row);
    final highest = viewport.getOffsetToReveal(row, 0).offset - room.top;
    final lowest = viewport.getOffsetToReveal(row, 1).offset + room.bottom;
    if (position.pixels > highest) {
      position.jumpTo(highest);
    } else if (position.pixels < lowest) {
      position.jumpTo(lowest.clamp(0, position.maxScrollExtent));
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context, widget.menuStyle);
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final groups = _matches();

    return MenuStyleScope(
      style: widget.menuStyle,
      child: Focus(
        focusNode: _keys,
        skipTraversal: true,
        onKeyEvent: _onKey,
        // A press on a row leaves the focus in the field.
        child: TextFieldTapRegion(
          child: Container(
            constraints: BoxConstraints(maxHeight: widget.maxHeight),
            clipBehavior: Clip.antiAlias,
            decoration: look.surface(lifted: widget.lifted),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PaletteField(
                  controller: _text,
                  focusNode: _field,
                  placeholder: widget.placeholder,
                  style: style,
                ),
                Flexible(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: groups.isEmpty
                          ? [
                              Semantics(
                                liveRegion: true,
                                child: const MenuEmpty('No results found.'),
                              ),
                            ]
                          : _rows(look, groups),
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
    var index = 0;
    return [
      for (final group in groups)
        Padding(
          padding: look.padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (group.heading.isNotEmpty) MenuHeading(group.heading),
              for (final item in group.items) _row(item, index++),
            ],
          ),
        ),
    ];
  }

  Widget _row(RefractionCommandItem item, int index) {
    final active = index == _active;
    return MergeSemantics(
      key: active ? _activeRow : null,
      child: Semantics(
        button: true,
        selected: active,
        child: MouseRegion(
          // Not when it enters: a list that scrolls by the keys passes under a
          // pointer that lies still.
          onHover: active ? null : (_) => setState(() => _active = index),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: item.onSelected,
            child: MenuRow(
              icon: item.icon,
              shortcut: item.shortcut,
              active: active,
              child: Text(item.label),
            ),
          ),
        ),
      ),
    );
  }
}
