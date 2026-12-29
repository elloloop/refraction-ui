import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../components/dropdown_menu.dart';
import '../components/field.dart';
import '../components/highlight_text.dart';
import '../components/placement.dart';
import '../theme/refraction_theme.dart';
import 'anchored_panel.dart';
import 'field_frame.dart';
import 'field_status.dart';
import 'field_text.dart';
import 'focus_ring.dart';
import 'menu_host.dart';
import 'menu_look.dart';
import 'multi_combobox_logic.dart';
import 'picker_surface.dart';
import 'pressable.dart';
import 'selectable_words.dart';
import 'theme_measures.dart';
import 'typeahead.dart';
import 'window_media.dart';
import 'line_icons.dart';

/// What the styles of all fields that open a list have in common.
abstract interface class SelectFieldStyle {
  Color? get background;
  Color? get foreground;
  Color? get placeholderColor;
  Color? get iconColor;
  Color? get borderColor;
  Color? get hoverBorderColor;
  Color? get focusRingColor;
  double? get borderWidth;
  BorderRadius? get borderRadius;
  double? get height;
  EdgeInsetsGeometry? get padding;
  TextStyle? get textStyle;
  List<BoxShadow>? get shadow;
  RefractionMenuStyle? get menu;
}

/// The field that shows what was chosen and opens a list: a button with the
/// look of an input.
class SelectTrigger extends StatelessWidget {
  const SelectTrigger({
    super.key,
    required this.child,
    required this.style,
    required this.onPressed,
    required this.open,
    this.semanticLabel,
    this.focusNode,
    this.empty = false,
    this.dimmed = false,
    this.disabledOpacity,
    this.invalid = false,
    this.invalidColor,
    this.readOnly = false,
    this.readOnlyBackground,
    this.fills = true,
    this.minWidth = 0,
    this.ringed = true,
    this.height,
    this.textStyle,
    this.semanticValue,
  });

  /// What was chosen, or the placeholder.
  final Widget child;

  /// What a screen reader says is chosen, apart from the name of the field, in
  /// place of the words of [child].
  final String? semanticValue;

  /// A resolved one.
  final SelectFieldStyle? style;

  /// Opens and closes the list. Without it the field cannot be opened.
  final VoidCallback? onPressed;
  final bool open;

  /// The name of the field, where no field around it has one.
  final String? semanticLabel;
  final FocusNode? focusNode;

  /// Whether [child] is the placeholder.
  final bool empty;

  /// Whether it is drawn as disabled.
  final bool dimmed;

  /// How much shows of one that is [dimmed], over the theme's.
  final double? disabledOpacity;

  /// Whether the choice is wrong. It is also while the field around it has an
  /// error.
  final bool invalid;

  /// The outline and ring while it is wrong, over the usual ones.
  final Color? invalidColor;

  /// Whether the choice can only be read: filled, and without an answer to the
  /// pointer.
  final bool readOnly;
  final Color? readOnlyBackground;

  /// Whether it takes all the width there is, or only what [child] needs.
  final bool fills;

  /// The least width, where there is the room for it.
  final double minWidth;

  /// Whether the focus may show; it does not after a press with the mouse.
  final bool ringed;

  /// The height and text of its size, when that is not the usual one.
  final double? height;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: RefractionFieldControl(
      label: semanticLabel,
      invalid: invalid,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        expanded: open,
        value: semanticValue,
        child: Opacity(
          opacity: dimmed
              ? disabledOpacity ?? context.refractionTheme.disabledOpacity
              : 1,
          child: Pressable(
            focusNode: focusNode,
            onPressed: onPressed,
            builder: (context, hovered, focused) =>
                _box(context, hovered, open || focused && ringed),
          ),
        ),
      ),
    ),
  );

  Widget _box(BuildContext context, bool hovered, bool ring) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final style = this.style;
    final radius = style?.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final iconColor = style?.iconColor ?? colors.mutedForeground;
    final stateColor = invalid || FieldStatus.invalidOf(context)
        ? invalidColor ?? colors.destructiveText
        : null;
    final value = IconTheme.merge(
      data: IconThemeData(size: _iconSize, color: iconColor),
      child: DefaultTextStyle.merge(
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style:
            fieldText(
              (textStyle ?? data.resolvedTypography.body).merge(
                style?.textStyle,
              ),
            ).copyWith(
              // In the middle of its line, like what is typed into an input.
              leadingDistribution: TextLeadingDistribution.even,
              color: empty
                  ? style?.placeholderColor ?? colors.placeholder
                  : style?.foreground ?? colors.foreground,
            ),
        child: ExcludeSemantics(excluding: semanticValue != null, child: child),
      ),
    );
    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      constraints: BoxConstraints(
        minWidth: minWidth,
        minHeight: style?.height ?? height ?? data.controlHeightMd,
      ),
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: data.spacingMd,
            vertical: data.spacingXs,
          ),
      decoration: BoxDecoration(
        color:
            (readOnly ? readOnlyBackground : null) ??
            style?.background ??
            (readOnly ? colors.muted : colors.background),
        borderRadius: radius,
        border: Border.all(
          color:
              stateColor ??
              (hovered && !dimmed && !readOnly
                  ? style?.hoverBorderColor ??
                        style?.borderColor ??
                        colors.foreground.withValues(alpha: 0.25)
                  : style?.borderColor ?? colors.input),
          width: style?.borderWidth ?? data.lineWidth,
        ),
        boxShadow: style?.shadow ?? fieldShadow(data, readOnly: readOnly),
      ),
      // Over the outline, so nothing moves.
      foregroundDecoration: focusRing(
        shown: ring,
        color: stateColor ?? style?.focusRingColor ?? colors.ring,
        width: data.focusRingWidth,
        borderRadius: radius,
        gap: fieldRingGap,
      ),
      child: Row(
        mainAxisSize: fills ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: data.spacingSm,
        children: [
          fills ? Expanded(child: value) : Flexible(child: value),
          RefractionIcon(
            RefractionIcons.chevronDown,
            size: _iconSize,
            color: iconColor,
          ),
        ],
      ),
    );
  }
}

const double _iconSize = 16;

/// The least width of a list, which is otherwise as wide as its field.
const double _listWidth = 160;

/// The words of one choice in a list; those of a chosen one are heavier where
/// [weighted].
class ChoiceLabel extends StatelessWidget {
  const ChoiceLabel(
    this.text, {
    super.key,
    required this.chosen,
    this.oneLine = false,
    this.weighted = true,
    this.active = false,
    this.query = '',
    this.leading,
  });

  final String text;
  final bool chosen;

  /// Whether the words of a [chosen] one are heavier. Not where several can be
  /// chosen and the check alone says which.
  final bool weighted;

  /// Whether what is too long ends in "…", where all rows have one height.
  final bool oneLine;

  /// Whether its row is the active one.
  final bool active;

  /// What was typed, to mark the letters that match it.
  final String query;

  /// Before the words, such as an icon. A screen reader does not hear of it.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    final maxLines = oneLine ? 1 : null;
    final overflow = oneLine ? TextOverflow.ellipsis : null;
    final style = TextStyle(
      fontWeight: chosen && weighted
          ? FontWeight.w500
          : look.itemTextStyle.fontWeight ?? FontWeight.normal,
    );
    final terms = RefractionHighlightText.splitQuery(query);
    final words = terms.isEmpty
        ? Text(text, maxLines: maxLines, overflow: overflow, style: style)
        // The row is pressed, so its words must not take the press to select.
        : UnselectableWords(
            child: RefractionHighlightText(
              text,
              terms: terms,
              maxLines: maxLines,
              overflow: overflow,
              style: style,
              markStyle: look.matchStyle(active: active),
            ),
          );
    if (leading == null) return words;
    return Row(
      spacing: look.itemGap,
      children: [
        ExcludeSemantics(child: leading),
        Expanded(child: words),
      ],
    );
  }
}

/// A row to choose, with a check at its end when it is chosen.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.child,
    required this.chosen,
    required this.active,
    required this.onTap,
    required this.onPointed,
    this.enabled = true,
    this.showFocus = false,
    this.keepsCheckRoom = true,
  });

  /// Whether a row that is not chosen keeps the check's place, so that all
  /// labels have the same room. Without, its label takes that room too.
  final bool keepsCheckRoom;

  final Widget child;
  final bool chosen;

  /// Whether it is the one row the pointer or the keyboard is on.
  final bool active;
  final bool enabled;
  final bool showFocus;
  final VoidCallback onTap;

  /// Called when a mouse moves over it. Not when the list moves under the
  /// mouse, which would take the row from the keyboard.
  final VoidCallback onPointed;

  @override
  Widget build(BuildContext context) {
    final size = MenuLook.of(context).iconSize;
    return MouseRegion(
      onHover: (_) {
        if (enabled) onPointed();
      },
      child: MergeSemantics(
        child: Semantics(
          button: true,
          enabled: enabled,
          selected: chosen,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: MenuRow(
              active: active,
              showFocus: showFocus,
              disabled: !enabled,
              trailing: chosen || keepsCheckRoom
                  ? SizedBox.square(
                      dimension: size,
                      child: chosen
                          ? const ExcludeSemantics(
                              child: RefractionIcon(RefractionIcons.check),
                            )
                          : null,
                    )
                  : null,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// The height of every row in a list of single lines, which is built only
/// where it shows.
double choiceRowExtent(BuildContext context) {
  final look = MenuLook.of(context);
  final text = look.itemTextStyle;
  return math.max(
    look.itemHeight,
    MediaQuery.textScalerOf(context).scale(text.fontSize ?? 14) *
            (text.height ?? 1.5) +
        look.itemPadding.vertical,
  );
}

/// The room between the surface and its rows. The edge of the surface takes
/// room of its own.
EdgeInsets listRoom(MenuLook look) => look.padding;

/// How wide a row of [ChoiceRow] has to be to show the longest of [labels] on
/// one line, with the room around it and the list's edge.
double choiceListWidth(
  BuildContext context,
  Iterable<({String label, bool leading, bool chosen})> labels,
) {
  final look = MenuLook.of(context);
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  );
  var widest = 0.0;
  final style = DefaultTextStyle.of(context).style.merge(look.itemTextStyle);
  for (final (:label, :leading, :chosen) in labels) {
    painter
      ..text = TextSpan(
        text: label,
        // A chosen one is heavier.
        style: chosen ? style.copyWith(fontWeight: FontWeight.w500) : style,
      )
      ..layout();
    widest = math.max(
      widest,
      painter.width + (leading ? look.iconSize + look.itemGap : 0),
    );
  }
  painter.dispose();
  return (widest +
          look.itemGap +
          look.iconSize +
          look.itemPadding.horizontal +
          look.padding.horizontal +
          look.borderWidth * 2)
      .ceilToDouble();
}

/// One row of a [SelectField].
class SelectChoice {
  const SelectChoice({
    required this.build,
    required this.chosen,
    required this.onChosen,
    this.enabled = true,
    this.heading,
    this.label,
  });

  /// Draws what is in the row, for whether the row is the active one.
  final Widget Function(bool active) build;
  final bool chosen;
  final bool enabled;
  final VoidCallback onChosen;

  /// The heading of the group that starts with this row.
  final String? heading;

  /// The words of the row, for typing to it. A row without them cannot be
  /// typed to.
  final String? label;
}

/// A field that opens a list of choices.
///
/// Down, Up, Enter and Space open it. In the list the arrows, Home and End
/// move, Enter and Space choose, Escape closes it, and Tab closes it and moves
/// on. The rows take the focus, so that a screen reader reads them.
class SelectField extends StatefulWidget {
  const SelectField({
    super.key,
    required this.child,
    required this.choices,
    required this.style,
    this.semanticLabel,
    this.empty = false,
    this.canOpen = true,
    this.dimmed = false,
    this.disabledOpacity,
    this.invalid = false,
    this.invalidColor,
    this.readOnly = false,
    this.readOnlyBackground,
    this.focusNode,
    this.fills = true,
    this.minWidth = 0,
    this.staysOpen = false,
    this.maxListHeight = 320,
    this.height,
    this.textStyle,
    this.semanticValue,
  });

  /// See [SelectTrigger].
  final Widget child;
  final String? semanticValue;
  final SelectFieldStyle? style;
  final String? semanticLabel;
  final bool empty;
  final bool dimmed;
  final double? disabledOpacity;
  final bool invalid;
  final Color? invalidColor;
  final bool readOnly;
  final Color? readOnlyBackground;
  final FocusNode? focusNode;
  final bool fills;
  final double minWidth;
  final double? height;
  final TextStyle? textStyle;

  final List<SelectChoice> choices;
  final bool canOpen;

  /// Whether the list stays after a choice, to make another one.
  final bool staysOpen;

  /// The most the list is high, where the window has the room.
  final double maxListHeight;

  @override
  State<SelectField> createState() => _SelectFieldState();
}

class _SelectFieldState extends State<SelectField> {
  final _list = OverlayPortalController();
  final _scroll = ScrollController();
  FocusNode? _ownField;
  FocusNode get _field =>
      widget.focusNode ?? (_ownField ??= FocusNode(debugLabel: 'SelectField'));

  /// One for each row, and more if there were more rows once.
  final _rows = <FocusNode>[];
  int _active = -1;

  /// Whether a key was the last thing used: only then the focus has a ring.
  bool _keyed = true;

  /// The letters typed to find a row, until a pause.
  String _typed = '';
  Timer? _pause;

  bool get _canOpen => widget.canOpen && widget.choices.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _addRows();
  }

  @override
  void didUpdateWidget(SelectField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _addRows();
    // The active row may be one of those that are gone.
    if (_active >= widget.choices.length) _active = _next(-1, 1);
    // Hiding marks the overlay for a rebuild, which cannot be done here.
    if (_list.isShowing && !_canOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
    }
  }

  @override
  void dispose() {
    _pause?.cancel();
    for (final row in _rows) {
      row.dispose();
    }
    _ownField?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _addRows() {
    while (_rows.length < widget.choices.length) {
      // Tab leaves the list.
      _rows.add(FocusNode(debugLabel: 'SelectChoice', skipTraversal: true));
    }
  }

  int _next(int from, int step) => stepEnabled(
    [for (final choice in widget.choices) choice.enabled],
    from,
    step,
  );

  /// Goes to the row whose words start with what was typed, and opens the list
  /// for it. Choosing it takes Enter or Space, as after the arrows.
  KeyEventResult _type(KeyEvent event) {
    final letter = event.character;
    final keys = HardwareKeyboard.instance;
    if (letter == null ||
        letter.length != 1 ||
        letter.trim().isEmpty ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        !_canOpen) {
      return KeyEventResult.ignored;
    }
    final labels = [
      for (final choice in widget.choices) choice.enabled ? choice.label : null,
    ];
    if (labels.every((label) => label == null)) return KeyEventResult.ignored;
    _pause?.cancel();
    _pause = Timer(MenuHost.typeaheadPause, () => _typed = '');
    _typed += letter.toLowerCase();
    final from = _list.isShowing
        ? _active
        : widget.choices.indexWhere((choice) => choice.chosen);
    final found = typeaheadIndex(labels, _typed, from);
    if (!_list.isShowing) _open(byKey: true);
    if (found >= 0) {
      setState(() => _active = found);
      // A list that has just opened focuses it once its rows are there.
      if (_rows[found].context != null) {
        _rows[found].requestFocus();
        _reveal(found);
      }
    }
    return KeyEventResult.handled;
  }

  void _open({required bool byKey, bool fromEnd = false}) {
    final chosen = widget.choices.indexWhere(
      (choice) => choice.chosen && choice.enabled,
    );
    setState(() {
      _keyed = byKey;
      _active = chosen >= 0 ? chosen : _next(-1, fromEnd ? -1 : 1);
      _list.show();
    });
    // Once the rows are there to take it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_list.isShowing) return;
      _active < 0 ? _field.requestFocus() : _rows[_active].requestFocus();
      _reveal(_active, inMiddle: true);
    });
  }

  void _close() {
    _typed = '';
    if (_list.isShowing) setState(_list.hide);
  }

  /// Closes it, with the focus back on the field.
  void _closeAndReturn({bool byKey = false}) {
    if (!_list.isShowing) return;
    _keyed = byKey;
    _close();
    _field.requestFocus();
  }

  void _toggle() => _list.isShowing ? _closeAndReturn() : _open(byKey: false);

  /// Scrolls the list to a row, and no further than it has to. When the list
  /// opens the row is [inMiddle], so that its neighbours on both sides show.
  void _reveal(int index, {bool inMiddle = false}) {
    if (index < 0 || !_scroll.hasClients) return;
    final position = _scroll.position;
    // The ends, with the heading and the room there.
    if (index == 0) return _scroll.jumpTo(position.minScrollExtent);
    if (index == widget.choices.length - 1) {
      return _scroll.jumpTo(position.maxScrollExtent);
    }
    // Only this list: the page around the field must not move.
    final row = _rows[index].context?.findRenderObject();
    if (row == null) return;
    if (inMiddle) {
      position.ensureVisible(row, alignment: 0.5);
      return;
    }
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      position.ensureVisible(row, alignmentPolicy: policy);
    }
  }

  void _move(int from, int step) {
    final next = _next(from, step);
    if (next < 0) return;
    setState(() => _active = next);
    _rows[next].requestFocus();
    _reveal(next);
  }

  void _point(int index) {
    if (_active == index && !_keyed) return;
    setState(() {
      _active = index;
      _keyed = false;
    });
    _rows[index].requestFocus();
  }

  void _choose(int index, {bool byKey = false}) {
    if (index < 0 || !widget.choices[index].enabled) return;
    if (widget.staysOpen) {
      if (!byKey) _point(index);
    } else {
      _closeAndReturn(byKey: byKey);
    }
    widget.choices[index].onChosen();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (!_keyed) setState(() => _keyed = true);
    final key = event.logicalKey;
    final chooses =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space;
    if (!_list.isShowing) {
      if (!_canOpen ||
          event is! KeyDownEvent ||
          !chooses &&
              key != LogicalKeyboardKey.arrowDown &&
              key != LogicalKeyboardKey.arrowUp) {
        return _type(event);
      }
      _open(byKey: true, fromEnd: key == LogicalKeyboardKey.arrowUp);
    } else if (chooses) {
      // Not again and again while the key is held.
      if (event is KeyDownEvent) _choose(_active, byKey: true);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _move(_active, 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _move(_active, -1);
    } else if (key == LogicalKeyboardKey.home) {
      _move(-1, 1);
    } else if (key == LogicalKeyboardKey.end) {
      _move(-1, -1);
    } else if (key == LogicalKeyboardKey.escape) {
      _closeAndReturn(byKey: true);
    } else if (key == LogicalKeyboardKey.tab) {
      _closeAndReturn(byKey: true);
      HardwareKeyboard.instance.isShiftPressed
          ? _field.previousFocus()
          : _field.nextFocus();
    } else {
      return _type(event);
    }
    return KeyEventResult.handled;
  }

  Widget _row(int index) {
    final choice = widget.choices[index];
    final active = index == _active;
    return Focus(
      focusNode: _rows[index],
      canRequestFocus: choice.enabled,
      child: ChoiceRow(
        chosen: choice.chosen,
        enabled: choice.enabled,
        active: active,
        showFocus: active && _keyed,
        onTap: () => _choose(index),
        onPointed: () => _point(index),
        child: choice.build(active),
      ),
    );
  }

  Widget _buildList(BuildContext context) => TapRegion(
    groupId: this,
    child: MenuStyleScope(
      style: widget.style?.menu,
      child: PickerListSurface(
        child: Builder(
          builder: (context) => SingleChildScrollView(
            controller: _scroll,
            padding: listRoom(MenuLook.of(context)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, choice) in widget.choices.indexed) ...[
                  if (choice.heading case final heading?) MenuHeading(heading),
                  _row(index),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: _onKey,
    onFocusChange: (inside) {
      if (inside) return;
      _close();
      _keyed = true;
    },
    child: TapRegion(
      groupId: this,
      onTapOutside: (_) => _closeAndReturn(),
      child: ChoiceListAnchor(
        controller: _list,
        minWidth: _listWidth,
        maxHeight: widget.maxListHeight,
        listBuilder: _buildList,
        child: SelectTrigger(
          style: widget.style,
          semanticLabel: widget.semanticLabel,
          focusNode: _field,
          onPressed: _canOpen ? _toggle : null,
          open: _list.isShowing,
          empty: widget.empty,
          dimmed: widget.dimmed,
          disabledOpacity: widget.disabledOpacity,
          invalid: widget.invalid,
          invalidColor: widget.invalidColor,
          readOnly: widget.readOnly,
          readOnlyBackground: widget.readOnlyBackground,
          fills: widget.fills,
          minWidth: widget.minWidth,
          ringed: _keyed,
          height: widget.height,
          textStyle: widget.textStyle,
          semanticValue: widget.semanticValue,
          child: widget.child,
        ),
      ),
    ),
  );
}

/// Shows a list beside [child], on the side where its own height fits: below
/// when it does, otherwise on the side with more room.
///
/// While it is open the side is that of the tallest the list has been, so a
/// search that makes it shorter does not make it jump across [child].
class ChoiceListAnchor extends StatefulWidget {
  const ChoiceListAnchor({
    super.key,
    required this.controller,
    required this.child,
    required this.listBuilder,
    required this.minWidth,
    required this.maxHeight,
    this.gap = 4,
    this.align = RefractionPlacementAlign.start,
  });

  final OverlayPortalController controller;
  final Widget child;
  final WidgetBuilder listBuilder;

  /// The least width; the list is never narrower than [child].
  final double minWidth;
  final double maxHeight;

  /// Between [child] and the list.
  final double gap;

  /// Which edges of the list and [child] line up.
  final RefractionPlacementAlign align;

  @override
  State<ChoiceListAnchor> createState() => _ChoiceListAnchorState();
}

class _ChoiceListAnchorState extends State<ChoiceListAnchor> {
  /// The room the list keeps from the window's edges.
  static const _margin = 8.0;

  final _tallest = _Tallest();

  @override
  Widget build(BuildContext context) {
    if (!widget.controller.isShowing) _tallest.height = 0;
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: widget.controller,
      overlayChildBuilder: (context, info) {
        final media = windowMediaOf(context);
        final anchor = MatrixUtils.transformRect(
          info.childPaintTransform,
          Offset.zero & info.childSize,
        );
        return CustomSingleChildLayout(
          delegate: _ListPlacement(
            anchor: anchor,
            window: Rect.fromLTRB(
              _margin,
              media.padding.top + _margin,
              info.overlaySize.width - _margin,
              info.overlaySize.height -
                  math.max(media.padding.bottom, media.viewInsets.bottom) -
                  _margin,
            ),
            most: Size(
              math.max(anchor.width, widget.minWidth),
              widget.maxHeight,
            ),
            gap: widget.gap,
            align: widget.align,
            direction: Directionality.of(context),
            tallest: _tallest,
          ),
          child: Builder(builder: widget.listBuilder),
        );
      },
      child: widget.child,
    );
  }
}

/// The greatest height a list has had since it opened.
class _Tallest {
  double height = 0;
}

class _ListPlacement extends SingleChildLayoutDelegate {
  const _ListPlacement({
    required this.anchor,
    required this.window,
    required this.most,
    required this.gap,
    required this.align,
    required this.direction,
    required this.tallest,
  });

  final Rect anchor;
  final Rect window;

  /// The width, and the most it is high.
  final Size most;
  final double gap;
  final RefractionPlacementAlign align;
  final TextDirection direction;
  final _Tallest tallest;

  ({Rect area, bool below}) _place(Size wanted) => placePanel(
    anchor: anchor,
    window: window,
    wanted: wanted,
    direction: direction,
    gap: gap,
  );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final room = _place(
      Size(most.width, tallest.height > 0 ? tallest.height : most.height),
    ).area.size;
    return BoxConstraints(
      minWidth: room.width,
      maxWidth: room.width,
      maxHeight: math.min(room.height, most.height),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    tallest.height = math.max(tallest.height, childSize.height);
    final below = _place(Size(childSize.width, tallest.height)).below;
    final ltr = direction == TextDirection.ltr;
    final start = switch (align) {
      RefractionPlacementAlign.start =>
        ltr ? anchor.left : anchor.right - childSize.width,
      RefractionPlacementAlign.center => anchor.center.dx - childSize.width / 2,
      RefractionPlacementAlign.end =>
        ltr ? anchor.right - childSize.width : anchor.left,
    };
    return Offset(
      start.clamp(window.left, window.right - childSize.width),
      below ? anchor.bottom + gap : anchor.top - gap - childSize.height,
    );
  }

  @override
  bool shouldRelayout(_ListPlacement oldDelegate) =>
      anchor != oldDelegate.anchor ||
      window != oldDelegate.window ||
      most != oldDelegate.most ||
      gap != oldDelegate.gap ||
      align != oldDelegate.align ||
      direction != oldDelegate.direction;
}
