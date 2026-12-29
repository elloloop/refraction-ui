import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/selectable_words.dart';
import '../internal/card_surface.dart';
import '../internal/focus_ring.dart';
import '../internal/kanban_moves.dart';
import '../internal/kanban_mover.dart';
import '../internal/keyboard_scroll_region.dart';
import '../internal/press_actions.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'badge.dart';
import 'button.dart';
import 'icon_button.dart';
import '../internal/line_icons.dart';
import 'kanban_board/column_row.dart';
import 'kanban_board/css_colors.dart';

export '../internal/kanban_moves.dart' show KanbanMove;

/// Reads a color as CSS writes it: a name, `#RGB`, `#RRGGBB`, `#RRGGBBAA`, `rgb()`,
/// `rgba()`, `hsl()` or `hsla()`. Null for anything else.
Color? _parseColor(String? text) {
  final color = text?.trim().toLowerCase();
  if (color == null) return null;
  final named = cssColors[color];
  if (named != null) return Color(named);
  if (color.startsWith('#')) {
    var hex = color.substring(1);
    if (hex.length == 3 || hex.length == 4) {
      hex = [for (final digit in hex.split('')) '$digit$digit'].join();
    }
    if (hex.length == 6) hex = '${hex}ff';
    final value = hex.length == 8 ? int.tryParse(hex, radix: 16) : null;
    // The alpha comes last in CSS and first in a [Color].
    return value == null ? null : Color((value >> 8) | ((value & 0xFF) << 24));
  }
  final call = RegExp(r'^(rgb|hsl)a?\((.*)\)$').firstMatch(color);
  if (call == null) return null;
  // Spaces inside the brackets leave an empty part at either end.
  final parts = [
    for (final part in call[2]!.split(RegExp(r'[\s,/]+')))
      if (part.isNotEmpty) part,
  ];
  if (parts.length < 3) return null;
  double? part(int index, double whole) {
    final written = parts[index];
    final percent = written.endsWith('%');
    final number = double.tryParse(
      percent ? written.substring(0, written.length - 1) : written,
    );
    if (number == null) return null;
    return (percent ? number / 100 : number / whole).clamp(0, 1).toDouble();
  }

  final alpha = parts.length > 3 ? part(3, 1) : 1.0;
  if (alpha == null) return null;
  if (call[1] == 'rgb') {
    final red = part(0, 255), green = part(1, 255), blue = part(2, 255);
    if (red == null || green == null || blue == null) return null;
    return Color.from(alpha: alpha, red: red, green: green, blue: blue);
  }
  final hue = double.tryParse(parts[0].replaceFirst('deg', ''));
  final saturation = part(1, 100), lightness = part(2, 100);
  if (hue == null || saturation == null || lightness == null) return null;
  return HSLColor.fromAHSL(alpha, hue % 360, saturation, lightness).toColor();
}

/// The look of a [RefractionKanbanBoard], its columns and its cards, down to
/// the pixel.
///
/// What a field leaves out comes from the theme's tokens.
class RefractionKanbanBoardStyle
    extends RefractionComponentStyle<RefractionKanbanBoardStyle> {
  /// The height of the board. Without one it is as high as its highest column,
  /// or as high as its parent makes it.
  final double? height;

  /// The room between the columns.
  final double? gap;

  /// The width of a column.
  final double? columnWidth;

  /// The fill of a column.
  final Color? columnBackground;

  /// The outline of a column, once it has a [columnBorderWidth].
  final Color? columnBorderColor;

  /// The width of the outline of a column. It has none by default.
  final double? columnBorderWidth;

  /// The corners of a column.
  final BorderRadius? columnBorderRadius;

  /// The room inside a column, around its header, note and cards.
  final double? columnPadding;

  /// The room above and below in a column. Defaults to [columnPadding].
  final double? columnVerticalPadding;

  /// The title of a column, on top of the theme's label.
  final TextStyle? titleTextStyle;

  /// The fill behind the number of cards.
  final Color? countBackground;

  /// The corners behind the number of cards.
  final BorderRadius? countBorderRadius;

  /// The number of cards, on top of the theme's caption.
  final TextStyle? countTextStyle;

  /// The bar of a column that names no accent of its own.
  final Color? accentColor;

  /// The height of the bar, and of the accent of a card.
  final double? accentHeight;

  /// The fill of the note.
  final Color? noteBackground;

  /// The corners of the note.
  final BorderRadius? noteBorderRadius;

  /// The note, on top of the theme's caption.
  final TextStyle? noteTextStyle;

  /// The room between the cards.
  final double? cardGap;

  /// The fill of a card.
  final Color? cardBackground;

  /// The fill of a clickable card under the pointer.
  final Color? cardHoverBackground;

  /// The outline of a card.
  final Color? cardBorderColor;

  /// The outline of a clickable card under the pointer.
  final Color? cardHoverBorderColor;

  /// The width of the outline of a card.
  final double? cardBorderWidth;

  /// The corners of a card.
  final BorderRadius? cardBorderRadius;

  /// The shadows under a card.
  final List<BoxShadow>? cardShadow;

  /// The room inside a card.
  final EdgeInsetsGeometry? cardPadding;

  /// The text of a card, on top of the theme's body text.
  final TextStyle? cardTextStyle;

  /// The fill behind the number of cards in a column that is over its limit.
  final Color? countOverBackground;

  /// That number, and the sign beside it.
  final Color? countOverForeground;

  /// The button that moves a card.
  final RefractionIconButtonStyle? moveButton;

  /// The line where a dragged card will land, and the edge of that column.
  final Color? dropLineColor;

  /// The width of that line and of that edge.
  final double? dropLineWidth;

  /// The shadows of the card under the pointer while it is dragged.
  final List<BoxShadow>? draggedShadow;

  /// The opacity of the place a dragged card comes from.
  final double? draggedOpacity;

  /// The buttons below the cards, for those left out and for a new one, on top
  /// of the theme's caption.
  final TextStyle? moreTextStyle;

  /// The least height of those buttons.
  final double? moreHeight;

  /// The corners of those buttons.
  final BorderRadius? moreBorderRadius;

  /// The text of those buttons under the pointer. Defaults to the color of
  /// [moreTextStyle].
  final Color? moreHoverForeground;

  /// The fill of those buttons under the pointer.
  final Color? moreHoverBackground;

  /// The focus ring of a card and of those buttons.
  final Color? focusRingColor;

  /// How long a card takes to change its colors.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionKanbanBoardStyle({
    this.height,
    this.gap,
    this.columnWidth,
    this.columnBackground,
    this.columnBorderColor,
    this.columnBorderWidth,
    this.columnBorderRadius,
    this.columnPadding,
    this.columnVerticalPadding,
    this.titleTextStyle,
    this.countBackground,
    this.countBorderRadius,
    this.countTextStyle,
    this.accentColor,
    this.accentHeight,
    this.noteBackground,
    this.noteBorderRadius,
    this.noteTextStyle,
    this.cardGap,
    this.cardBackground,
    this.cardHoverBackground,
    this.cardBorderColor,
    this.cardHoverBorderColor,
    this.cardBorderWidth,
    this.cardBorderRadius,
    this.cardShadow,
    this.cardPadding,
    this.cardTextStyle,
    this.countOverBackground,
    this.countOverForeground,
    this.moveButton,
    this.dropLineColor,
    this.dropLineWidth,
    this.draggedShadow,
    this.draggedOpacity,
    this.moreTextStyle,
    this.moreHeight,
    this.moreBorderRadius,
    this.moreHoverForeground,
    this.moreHoverBackground,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionKanbanBoardStyle merge(RefractionKanbanBoardStyle? other) {
    if (other == null) return this;
    return RefractionKanbanBoardStyle(
      height: height ?? other.height,
      gap: gap ?? other.gap,
      columnWidth: columnWidth ?? other.columnWidth,
      columnBackground: columnBackground ?? other.columnBackground,
      columnBorderColor: columnBorderColor ?? other.columnBorderColor,
      columnBorderWidth: columnBorderWidth ?? other.columnBorderWidth,
      columnBorderRadius: columnBorderRadius ?? other.columnBorderRadius,
      columnPadding: columnPadding ?? other.columnPadding,
      columnVerticalPadding:
          columnVerticalPadding ?? other.columnVerticalPadding,
      titleTextStyle:
          other.titleTextStyle?.merge(titleTextStyle) ?? titleTextStyle,
      countBackground: countBackground ?? other.countBackground,
      countBorderRadius: countBorderRadius ?? other.countBorderRadius,
      countTextStyle:
          other.countTextStyle?.merge(countTextStyle) ?? countTextStyle,
      accentColor: accentColor ?? other.accentColor,
      accentHeight: accentHeight ?? other.accentHeight,
      noteBackground: noteBackground ?? other.noteBackground,
      noteBorderRadius: noteBorderRadius ?? other.noteBorderRadius,
      noteTextStyle: other.noteTextStyle?.merge(noteTextStyle) ?? noteTextStyle,
      cardGap: cardGap ?? other.cardGap,
      cardBackground: cardBackground ?? other.cardBackground,
      cardHoverBackground: cardHoverBackground ?? other.cardHoverBackground,
      cardBorderColor: cardBorderColor ?? other.cardBorderColor,
      cardHoverBorderColor: cardHoverBorderColor ?? other.cardHoverBorderColor,
      cardBorderWidth: cardBorderWidth ?? other.cardBorderWidth,
      cardBorderRadius: cardBorderRadius ?? other.cardBorderRadius,
      cardShadow: cardShadow ?? other.cardShadow,
      cardPadding: cardPadding ?? other.cardPadding,
      cardTextStyle: other.cardTextStyle?.merge(cardTextStyle) ?? cardTextStyle,
      countOverBackground: countOverBackground ?? other.countOverBackground,
      countOverForeground: countOverForeground ?? other.countOverForeground,
      moveButton: moveButton?.merge(other.moveButton) ?? other.moveButton,
      dropLineColor: dropLineColor ?? other.dropLineColor,
      dropLineWidth: dropLineWidth ?? other.dropLineWidth,
      draggedShadow: draggedShadow ?? other.draggedShadow,
      draggedOpacity: draggedOpacity ?? other.draggedOpacity,
      moreTextStyle: other.moreTextStyle?.merge(moreTextStyle) ?? moreTextStyle,
      moreHeight: moreHeight ?? other.moreHeight,
      moreBorderRadius: moreBorderRadius ?? other.moreBorderRadius,
      moreHoverForeground: moreHoverForeground ?? other.moreHoverForeground,
      moreHoverBackground: moreHoverBackground ?? other.moreHoverBackground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }

  /// The style for a column or a card: its own, then the one of the board
  /// around it, then the theme's.
  static RefractionKanbanBoardStyle? _of(
    BuildContext context,
    RefractionKanbanBoardStyle? own,
  ) {
    final around = context
        .dependOnInheritedWidgetOfExactType<_BoardScope>()
        ?.style;
    return RefractionComponentStyle.resolve(
      context,
      own?.merge(around) ?? around,
    );
  }
}

/// Hands a board's own style to the columns and cards inside it.
class _BoardScope extends InheritedWidget {
  final RefractionKanbanBoardStyle? style;

  /// Whether each card is a button.
  final bool opens;

  const _BoardScope({
    required this.style,
    required this.opens,
    required super.child,
  });

  static bool opensCards(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BoardScope>()?.opens ?? false;

  @override
  bool updateShouldNotify(_BoardScope old) =>
      style != old.style || opens != old.opens;
}

/// A single column definition for the Kanban board.
class KanbanColumnDef {
  /// Unique identifier for this column (matches cards' column id).
  final String id;

  /// Display title of the column (e.g. stage name).
  final String title;

  /// The color of the bar under the title, as a hex code like `#00FF00`. Give
  /// [accentColor] instead where you have a [Color].
  final String? accent;

  /// The color of the bar under the title, such as one of the theme's own. It
  /// goes before [accent].
  final Color? accentColor;

  /// Optional note or gate description shown below the column header.
  final String? note;

  /// Most cards the column should hold. The header shows the count against it,
  /// as in "4/3", and warns once there are more. No card is refused for it.
  final int? limit;

  const KanbanColumnDef({
    required this.id,
    required this.title,
    this.accent,
    this.accentColor,
    this.note,
    this.limit,
  }) : assert(limit == null || limit >= 0, 'limit must not be negative');

  bool _isOver(int count) => limit != null && count > limit!;
}

/// What a [RefractionKanbanBoard] says and shows, for another language.
@immutable
class RefractionKanbanBoardLabels {
  /// Stands for a card on a board without `getCardLabel`.
  final String card;

  /// The name of the button that moves a card.
  final String Function(String card) move;

  /// The heading above the columns in its menu.
  final String moveTo;

  /// Moves a card one place up.
  final String moveUp;

  /// Moves a card one place down.
  final String moveDown;

  /// What a screen reader says once a card stands in its new place.
  final String Function(String card, String column, int position, int count)
  moved;

  /// What a screen reader says when a card cannot go there.
  final String Function(String card) refused;

  /// The number of cards in a column with a limit, for a screen reader.
  final String Function(int count, int limit) limit;

  /// Follows that number, and [moved], once a column holds more.
  final String overLimit;

  /// The button that adds a card.
  final String addCard;

  /// The name of that button for a screen reader. Let it start with [addCard],
  /// so that someone who says what they see can press it.
  final String Function(String column) addCardTo;

  /// The button for the cards a column leaves out, as many as it is given.
  final String Function(int count) more;

  /// Creates the words of a board, in English unless told otherwise.
  const RefractionKanbanBoardLabels({
    this.card = 'card',
    this.move = _move,
    this.moveTo = 'Move to',
    this.moveUp = 'Move up',
    this.moveDown = 'Move down',
    this.moved = _moved,
    this.refused = _refused,
    this.limit = _limit,
    this.overLimit = 'over the limit',
    this.addCard = 'Add card',
    this.addCardTo = _addCardTo,
    this.more = _more,
  });

  static String _move(String card) => 'Move $card';

  static String _moved(String card, String column, int position, int count) =>
      'Moved $card to $column, $position of $count';

  static String _refused(String card) => 'Cannot move $card there';

  static String _limit(int count, int limit) => '$count of $limit';

  static String _addCardTo(String column) => 'Add card to $column';

  static String _more(int count) => '+$count more';
}

/// The card surface inside a column.
///
/// On a board whose cards can be moved it leaves room at the end of its first
/// lines for the button that does so.
class RefractionKanbanCard extends StatelessWidget {
  /// Content of the card.
  final Widget child;

  /// The color of the top edge, as a hex code like `#00FF00`. Give
  /// [accentColor] instead where you have a [Color].
  final String? accent;

  /// The color of the top edge, such as one of the theme's own. It goes before
  /// [accent].
  final Color? accentColor;

  /// Whether the card answers to the pointer. A card with [onTap] does anyway,
  /// and on a board with `onCardTap` every card does.
  final bool clickable;

  /// Called when the card is tapped. A board tells of all its cards with
  /// `onCardTap`.
  final VoidCallback? onTap;

  /// The look of this one card, before the board's own style.
  final RefractionKanbanBoardStyle? style;

  const RefractionKanbanCard({
    super.key,
    required this.child,
    this.accent,
    this.accentColor,
    this.clickable = false,
    this.onTap,
    this.style,
  });

  Widget _surface(BuildContext context, bool hovered, bool focused) {
    final theme = context.refractionTheme;
    final style = RefractionKanbanBoardStyle._of(context, this.style);
    final accentColor = this.accentColor ?? _parseColor(accent);
    final background = style?.cardBackground ?? theme.colors.card;
    final borderRadius =
        style?.cardBorderRadius ?? BorderRadius.circular(theme.radiusSm);
    final padding = style?.cardPadding ?? EdgeInsets.all(theme.spacingMd);
    final buttonRoom = KanbanMoverCard.roomOf(context);

    return AnimatedContainer(
      duration: motionOf(context, style?.duration),
      curve: theme.motionCurve,
      decoration: cardSurface(
        theme,
        background: hovered
            ? style?.cardHoverBackground ?? cardHover(theme, background)
            : background,
        borderColor: hovered
            ? style?.cardHoverBorderColor ?? cardHoverBorder(theme)
            : style?.cardBorderColor,
        borderWidth: style?.cardBorderWidth ?? theme.lineWidth,
        borderRadius: borderRadius,
        shadow: style?.cardShadow ?? theme.elevationSm,
      ),
      foregroundDecoration: cardFocusRing(
        theme,
        shown: focused,
        color: style?.focusRingColor,
        borderRadius: borderRadius,
      ),
      // The accent ends where the corners begin.
      clipBehavior: accentColor == null ? Clip.none : Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (accentColor != null)
            Container(height: style?.accentHeight ?? 2, color: accentColor),
          Padding(
            padding: buttonRoom == 0
                ? padding
                : _besideButton(context, padding, buttonRoom),
            child: DefaultTextStyle(
              style: theme.resolvedTypography.body
                  .copyWith(
                    height: 20 / theme.resolvedTypography.body.fontSize!,
                    color: theme.colors.cardForeground,
                  )
                  .merge(style?.cardTextStyle),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  /// The room inside a card whose end is under a button.
  EdgeInsets _besideButton(
    BuildContext context,
    EdgeInsetsGeometry padding,
    double room,
  ) {
    final text = Directionality.of(context);
    final inside = padding.resolve(text);
    return switch (text) {
      TextDirection.ltr => inside.copyWith(right: math.max(inside.right, room)),
      TextDirection.rtl => inside.copyWith(left: math.max(inside.left, room)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final opens = _CardOpens.of(context);
    if (opens != null && onTap == null) {
      return _surface(context, opens.hovered, false);
    }
    if (!clickable && onTap == null) return _surface(context, false, false);
    if (onTap == null) {
      return _Hover(
        builder: (context, hovered) => _surface(context, hovered, false),
      );
    }
    return Pressable(onPressed: onTap, builder: _surface);
  }
}

/// Knows whether the pointer is over a card that somebody else listens to.
class _Hover extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered) builder;

  const _Hover({required this.builder});

  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: widget.builder(context, _hovered),
  );
}

/// Tells a card that a press on it opens it, and whether the pointer is there.
class _CardOpens extends InheritedWidget {
  final bool hovered;

  const _CardOpens({required this.hovered, required super.child});

  static _CardOpens? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CardOpens>();

  @override
  bool updateShouldNotify(_CardOpens old) => hovered != old.hovered;
}

/// Makes a button of whatever stands on a card. What can be pressed inside it
/// keeps its own presses, and stays a control of its own for a screen reader.
class _OpenCard extends StatefulWidget {
  /// The name of the button. Without one a screen reader reads what the card
  /// shows.
  final String? label;
  final VoidCallback onOpen;
  final Widget child;

  const _OpenCard({
    required this.label,
    required this.onOpen,
    required this.child,
  });

  @override
  State<_OpenCard> createState() => _OpenCardState();
}

class _OpenCardState extends State<_OpenCard> {
  final _focus = FocusNode(debugLabel: 'RefractionKanbanBoard card');
  bool _hovered = false;
  bool _ringShown = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionKanbanBoardStyle._of(context, null);
    return Semantics(
      container: true,
      explicitChildNodes: widget.label != null,
      button: true,
      label: widget.label,
      focusable: true,
      focused: _focus.hasPrimaryFocus,
      onTap: widget.onOpen,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: FocusableActionDetector(
          focusNode: _focus,
          includeFocusSemantics: false,
          mouseCursor: MouseCursor.defer,
          onFocusChange: (_) => setState(() {}),
          onShowFocusHighlight: (shown) => setState(() => _ringShown = shown),
          actions: pressActions(widget.onOpen),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.onOpen,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration:
                  cardFocusRing(
                    theme,
                    shown: _ringShown && _focus.hasPrimaryFocus,
                    color: style?.focusRingColor,
                    borderRadius:
                        style?.cardBorderRadius ??
                        BorderRadius.circular(theme.radiusSm),
                  ) ??
                  const BoxDecoration(),
              child: _CardOpens(hovered: _hovered, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

/// A single stage column with a header and optional note bar.
///
/// It needs a height from what is around it: its cards scroll between its title
/// and its [footer], which stay.
class RefractionKanbanColumn extends StatelessWidget {
  /// Column definition (id, title, accent, note, limit).
  final KanbanColumnDef def;

  /// Card count shown in the header badge. If omitted, derived from children.
  final int? count;

  /// Card elements placed inside the column.
  final List<Widget> children;

  /// What stands above the cards instead of the title and the number of cards.
  final Widget? header;

  /// What stands below the cards, and stays when they scroll. It takes the
  /// place of the button of [onAddCard].
  final Widget? footer;

  /// Shows a button below the cards that adds one.
  final VoidCallback? onAddCard;

  /// The level of the title among the headings of the page, from 1 to 6.
  final int headingLevel;

  /// What the column says and shows, for another language.
  final RefractionKanbanBoardLabels labels;

  /// The look of this one column, before the board's own style.
  final RefractionKanbanBoardStyle? style;

  const RefractionKanbanColumn({
    super.key,
    required this.def,
    this.count,
    required this.children,
    this.header,
    this.footer,
    this.onAddCard,
    this.headingLevel = 3,
    this.labels = const RefractionKanbanBoardLabels(),
    this.style,
  }) : assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  /// The number of cards, against the limit if there is one.
  Widget _count(BuildContext context, RefractionKanbanBoardStyle? style) {
    final colors = context.refractionTheme.colors;
    final count = this.count ?? children.length;
    final limit = def.limit;
    final isOver = def._isOver(count);
    final foreground = isOver
        ? style?.countOverForeground ?? colors.warningForeground
        : style?.countTextStyle?.color ?? colors.mutedForeground;
    final number = Text(
      limit == null ? '$count' : '$count/$limit',
      semanticsLabel: limit == null
          ? null
          : [
              labels.limit(count, limit),
              if (isOver) labels.overLimit,
            ].join(', '),
    );

    return Semantics(
      container: true,
      child: ConstrainedBox(
        // Round for one digit.
        constraints: const BoxConstraints(minWidth: 20),
        child: RefractionBadge(
          variant: isOver
              ? RefractionBadgeVariant.warning
              : RefractionBadgeVariant.secondary,
          style: RefractionBadgeStyle(
            background: isOver
                ? style?.countOverBackground ?? colors.warning
                : style?.countBackground ?? colors.background,
            foreground: foreground,
            borderRadius: style?.countBorderRadius,
            borderWidth: 0,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            textStyle: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ).merge(style?.countTextStyle),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: isOver
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      // Colour is not the only sign.
                      RefractionIcon(
                        RefractionIcons.overLimit,
                        size: 12,
                        color: foreground,
                      ),
                      number,
                    ],
                  )
                : number,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final text = theme.resolvedTypography;
    final style = RefractionKanbanBoardStyle._of(context, this.style);
    final padding = style?.columnPadding ?? theme.spacingMd;
    final verticalPadding = style?.columnVerticalPadding ?? padding;
    final borderWidth = style?.columnBorderWidth ?? 0;
    final note = def.note;
    final onAddCard = this.onAddCard;
    final footer =
        this.footer ??
        (onAddCard == null
            ? null
            : _QuietButton(
                style: this.style,
                icon: RefractionIcons.plus,
                text: labels.addCard,
                semanticLabel: labels.addCardTo(def.title),
                onPressed: onAddCard,
              ));
    final cardGap = style?.cardGap ?? theme.spacingSm;

    return Container(
      width: style?.columnWidth ?? 280,
      decoration: BoxDecoration(
        color: style?.columnBackground ?? colors.muted.withValues(alpha: 0.5),
        border: borderWidth > 0
            ? Border.all(
                color: style?.columnBorderColor ?? colors.border,
                width: borderWidth,
              )
            : null,
        borderRadius:
            style?.columnBorderRadius ?? BorderRadius.circular(theme.radiusLg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              padding,
              verticalPadding,
              padding,
              theme.spacingXs * 1.5,
            ),
            child: header ?? _title(context, style),
          ),
          // Without an accent the bar keeps its room, so that the cards of all
          // columns start on one line.
          Container(
            height: style?.accentHeight ?? 2,
            margin: EdgeInsets.symmetric(horizontal: padding),
            decoration: BoxDecoration(
              color:
                  def.accentColor ??
                  _parseColor(def.accent) ??
                  style?.accentColor ??
                  Colors.transparent,
              borderRadius: BorderRadius.circular(theme.radiusPill),
            ),
          ),
          if (note != null && note.isNotEmpty)
            // A paragraph of its own, not the name of the column.
            Semantics(
              container: true,
              child: Container(
                margin: EdgeInsets.fromLTRB(
                  padding,
                  theme.spacingSm,
                  padding,
                  0,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: theme.spacingXs * 2.5,
                  vertical: theme.spacingXs * 1.5,
                ),
                decoration: BoxDecoration(
                  color:
                      style?.noteBackground ??
                      colors.foreground.withValues(alpha: 0.05),
                  borderRadius:
                      style?.noteBorderRadius ??
                      BorderRadius.circular(theme.radiusSm),
                ),
                child: Text(
                  note,
                  style: text.caption
                      .copyWith(
                        height: 16 / text.caption.fontSize!,
                        color: colors.foreground.withValues(alpha: 0.8),
                      )
                      .merge(style?.noteTextStyle),
                ),
              ),
            ),
          Flexible(
            child: _ColumnCards(
              name: def.title,
              padding: _bodyPadding(
                theme,
                style,
              ).copyWith(bottom: footer == null ? null : cardGap),
              ringColor: style?.focusRingColor,
              children: [
                for (final (i, child) in children.indexed)
                  Padding(
                    // A card that changes its place keeps its state.
                    key: child.key == null ? null : ValueKey(child.key),
                    padding: EdgeInsets.only(top: i == 0 ? 0 : cardGap),
                    // Each card is read by itself.
                    child: SelectableLine(
                      child: Semantics(container: true, child: child),
                    ),
                  ),
              ],
            ),
          ),
          if (footer != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                padding,
                0,
                padding,
                verticalPadding,
              ),
              child: footer,
            ),
        ],
      ),
    );
  }

  /// The title of the column and the number of its cards.
  Widget _title(BuildContext context, RefractionKanbanBoardStyle? style) {
    final theme = context.refractionTheme;
    return Row(
      spacing: theme.spacingSm,
      children: [
        Expanded(
          child: Semantics(
            container: true,
            header: true,
            headingLevel: headingLevel,
            child: Text(
              def.title,
              style: theme.resolvedTypography.label
                  .copyWith(
                    color: theme.colors.foreground,
                    fontWeight: FontWeight.w600,
                  )
                  .merge(style?.titleTextStyle),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        _count(context, style),
      ],
    );
  }
}

/// The room around the cards of a column.
EdgeInsets _bodyPadding(
  RefractionThemeData theme,
  RefractionKanbanBoardStyle? style,
) {
  final padding = style?.columnPadding ?? theme.spacingMd;
  return EdgeInsets.fromLTRB(
    padding,
    theme.spacingSm,
    padding,
    style?.columnVerticalPadding ?? padding,
  );
}

/// The cards of a column. They are as high as they need, and scroll once there
/// is no room for them. The arrow keys scroll them too, as cards may hold
/// nothing that takes the focus.
class _ColumnCards extends StatefulWidget {
  /// What a screen reader calls them once they have the focus.
  final String name;
  final EdgeInsets padding;
  final Color? ringColor;
  final List<Widget> children;

  const _ColumnCards({
    required this.name,
    required this.padding,
    required this.ringColor,
    required this.children,
  });

  @override
  State<_ColumnCards> createState() => _ColumnCardsState();
}

class _ColumnCardsState extends State<_ColumnCards> {
  final _own = ScrollController();

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moving = KanbanMoverColumn.scrollOf(context);
    final list = ListView(
      controller: moving ?? _own,
      shrinkWrap: true,
      padding: widget.padding,
      children: widget.children,
    );
    // The buttons on the cards bring the keyboard to all of them.
    if (moving != null || _BoardScope.opensCards(context)) return list;
    return KeyboardScrollRegion(
      vertical: _own,
      semanticLabel: widget.name,
      ringColor: widget.ringColor,
      child: list,
    );
  }
}

/// A generic multi-column stage board.
///
/// With [onCardMove] people can move the cards: they drag one with a mouse, or
/// after they hold a finger on it; they press Shift and an arrow key; or they
/// choose a place in the menu of the button on the card, which needs no
/// dragging. The board changes nothing itself. It reports the move, and shows
/// it once [cards] have changed.
///
/// ```dart
/// RefractionKanbanBoard<Task>(
///   columns: const [
///     KanbanColumnDef(id: 'todo', title: 'To do'),
///     KanbanColumnDef(id: 'doing', title: 'Doing', limit: 3),
///   ],
///   cards: tasks,
///   getCardKey: (task) => task.id,
///   getCardColumnId: (task) => task.stage,
///   getCardLabel: (task) => task.title,
///   renderCard: (task, column) =>
///       RefractionKanbanCard(child: Text(task.title)),
///   onCardMove: (move) => setState(() {
///     tasks = move.applyTo(
///       tasks,
///       getCardKey: (task) => task.id,
///       getCardColumnId: (task) => task.stage,
///       setCardColumnId: (task, stage) => task.copyWith(stage: stage),
///     );
///   }),
/// )
/// ```
class RefractionKanbanBoard<T> extends StatefulWidget {
  /// Column definitions (order determines left-to-right render order).
  final List<KanbanColumnDef> columns;

  /// All cards to distribute into columns.
  final List<T> cards;

  /// Selector returning the column id for a card.
  final String Function(T card) getCardColumnId;

  /// Selector returning a unique key/id for a card.
  final String Function(T card) getCardKey;

  /// The name of a card, for its buttons and for what is said when it moves.
  /// Give it to a board with [onCardTap] or [onCardMove].
  final String Function(T card)? getCardLabel;

  /// Render a single card inside a column.
  ///
  /// While a card is dragged it is called once more for the copy that goes with
  /// the pointer, so leave out any [GlobalKey].
  final Widget Function(T card, KanbanColumnDef columnDef) renderCard;

  /// Max visible cards per column before showing "+N more". Defaults to 5.
  final int cardCap;

  /// Called when somebody presses a card, and not when they press a button or a
  /// link on it. Each card is a button then, for the keyboard too.
  final ValueChanged<T>? onCardTap;

  /// Called when the user taps "+N more" for a column.
  final void Function(String columnId)? onShowMore;

  /// Lets people move the cards, and is told where one goes. To refuse a move
  /// that only the app can judge, leave the [cards] as they are.
  final ValueChanged<KanbanMove>? onCardMove;

  /// Refuses a move by answering false, before [onCardMove] hears of it. A card
  /// that can go nowhere has no button to move it.
  final bool Function(KanbanMove move)? canMoveCard;

  /// Shows a button below the cards of each column that adds one.
  final void Function(String columnId)? onAddCard;

  /// What stands above the cards of a column instead of its title and the number
  /// of its cards; return null to keep those.
  final Widget? Function(KanbanColumnDef columnDef, int count)? columnHeader;

  /// What stands below the cards of a column, such as a field for a new one. It
  /// takes the place of the button of [onAddCard]; return null to keep that.
  final Widget? Function(KanbanColumnDef columnDef, int count)? columnFooter;

  /// The level of the column titles among the headings of the page, from 1 to
  /// 6.
  final int headingLevel;

  /// What the board says and shows, for another language.
  final RefractionKanbanBoardLabels labels;

  /// What a screen reader calls the whole board.
  final String semanticLabel;

  /// The look of this one board, before the theme's own style.
  final RefractionKanbanBoardStyle? style;

  const RefractionKanbanBoard({
    super.key,
    required this.columns,
    required this.cards,
    required this.getCardColumnId,
    required this.getCardKey,
    this.getCardLabel,
    required this.renderCard,
    this.cardCap = 5,
    this.onCardTap,
    this.onShowMore,
    this.onCardMove,
    this.canMoveCard,
    this.onAddCard,
    this.columnHeader,
    this.columnFooter,
    this.headingLevel = 3,
    this.labels = const RefractionKanbanBoardLabels(),
    this.semanticLabel = 'Board',
    this.style,
  }) : assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  @override
  State<RefractionKanbanBoard<T>> createState() =>
      _RefractionKanbanBoardState<T>();
}

class _RefractionKanbanBoardState<T> extends State<RefractionKanbanBoard<T>> {
  /// Scrolls the board while a card is dragged to its edge.
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final columns = widget.columns;
    final gap = style?.gap ?? theme.spacingMd;
    final isMovable = widget.onCardMove != null;
    final cards = [
      for (final def in columns)
        widget.cards.where((c) => widget.getCardColumnId(c) == def.id).toList(),
    ];

    // All columns are built, also those out of sight: a card can be moved to
    // one, and its name and place must be known by then.
    final board = SingleChildScrollView(
      controller: isMovable ? _scroll : null,
      scrollDirection: Axis.horizontal,
      // Room for a scrollbar under the columns.
      padding: EdgeInsets.only(bottom: theme.spacingSm),
      child: ColumnRow(
        gap: gap,
        children: [
          for (final (index, def) in columns.indexed)
            KeyedSubtree(
              // By id, so that what a column keeps stays with it when columns
              // change places. Two columns may share an id.
              key: ValueKey((
                def.id,
                columns.take(index).where((other) => other.id == def.id).length,
              )),
              child: _column(def, cards[index]),
            ),
        ],
      ),
    );
    // Where cards are dragged, a drag chooses no words.
    final area = isMovable
        ? _movable(theme, style, cards, board)
        : SelectableWords(child: board);
    final height = style?.height;

    return _BoardScope(
      style: widget.style,
      opens: widget.onCardTap != null,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.semanticLabel,
        child: height == null ? area : SizedBox(height: height, child: area),
      ),
    );
  }

  Widget _column(KanbanColumnDef def, List<T> cards) {
    final isMovable = widget.onCardMove != null;
    final onCardTap = widget.onCardTap;
    final labels = widget.labels;
    final onAddCard = widget.onAddCard;
    final visible = cards.take(widget.cardCap).toList();
    final overflow = cards.length - visible.length;

    Widget cardOf(T card) {
      final content = widget.renderCard(card, def);
      final child = onCardTap == null
          ? content
          : _OpenCard(
              label: widget.getCardLabel?.call(card),
              onOpen: () => onCardTap(card),
              child: content,
            );
      return isMovable
          ? KanbanMoverCard(id: widget.getCardKey(card), child: child)
          : child;
    }

    final column = RefractionKanbanColumn(
      def: def,
      count: cards.length,
      headingLevel: widget.headingLevel,
      labels: labels,
      header: widget.columnHeader?.call(def, cards.length),
      footer: widget.columnFooter?.call(def, cards.length),
      onAddCard: onAddCard == null ? null : () => onAddCard(def.id),
      children: [
        for (final card in visible)
          KeyedSubtree(
            key: ValueKey(widget.getCardKey(card)),
            child: cardOf(card),
          ),
        if (overflow > 0)
          _QuietButton(
            text: labels.more(overflow),
            onPressed: () => widget.onShowMore?.call(def.id),
          ),
      ],
    );
    return isMovable ? KanbanMoverColumn(id: def.id, child: column) : column;
  }

  Widget _movable(
    RefractionThemeData theme,
    RefractionKanbanBoardStyle? style,
    List<List<T>> cards,
    Widget board,
  ) {
    final labels = widget.labels;
    final shown = {
      for (final (i, def) in widget.columns.indexed)
        for (final card in cards[i].take(widget.cardCap))
          widget.getCardKey(card): (card: card, def: def),
    };

    return KanbanMover(
      describesCards: widget.getCardLabel == null,
      rules: KanbanMoveRules(
        columns: [
          for (final (i, def) in widget.columns.indexed)
            KanbanColumnCards(
              id: def.id,
              title: def.title,
              count: cards[i].length,
              isOver: def._isOver(cards[i].length),
              cardIds: [
                for (final card in cards[i].take(widget.cardCap))
                  widget.getCardKey(card),
              ],
            ),
        ],
        cardCap: widget.cardCap,
        canMove: widget.canMoveCard,
      ),
      onMove: widget.onCardMove!,
      nameOf: (id) => switch ((shown[id], widget.getCardLabel)) {
        (final at?, final label?) => label(at.card),
        _ => labels.card,
      },
      cardBuilder: (id) => switch (shown[id]) {
        final at? => widget.renderCard(at.card, at.def),
        null => const SizedBox.shrink(),
      },
      look: KanbanMoverLook(
        moveTo: labels.moveTo,
        moveUp: labels.moveUp,
        moveDown: labels.moveDown,
        move: labels.move,
        moved: (card, column, position) => [
          labels.moved(card, column.title, position, column.count),
          if (column.isOver) labels.overLimit,
        ].join(', '),
        refused: labels.refused,
        lineColor: style?.dropLineColor ?? theme.colors.primary,
        lineWidth: style?.dropLineWidth ?? 2,
        shadow: style?.draggedShadow ?? theme.elevationLg,
        draggedOpacity: style?.draggedOpacity ?? theme.disabledOpacity,
        cardBorderRadius:
            style?.cardBorderRadius ?? BorderRadius.circular(theme.radiusSm),
        columnBorderRadius:
            style?.columnBorderRadius ?? BorderRadius.circular(theme.radiusLg),
        bodyPadding: _bodyPadding(theme, style),
        button: style?.moveButton,
      ),
      scroll: _scroll,
      child: board,
    );
  }
}

/// "+N more" and "Add card": a quiet button as wide as the cards.
class _QuietButton extends StatelessWidget {
  final RefractionIconShape? icon;
  final String text;
  final String? semanticLabel;
  final VoidCallback onPressed;

  /// The style of the column; that of the board goes without saying.
  final RefractionKanbanBoardStyle? style;

  const _QuietButton({
    this.icon,
    required this.text,
    this.semanticLabel,
    required this.onPressed,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionKanbanBoardStyle._of(context, this.style);
    final own = style?.moreTextStyle?.color;

    return RefractionButton(
      variant: RefractionButtonVariant.ghost,
      size: RefractionButtonSize.sm,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      style: RefractionButtonStyle(
        hoverBackground:
            style?.moreHoverBackground ??
            colors.foreground.withValues(alpha: 0.07),
        foreground: own ?? colors.mutedForeground,
        hoverForeground: style?.moreHoverForeground ?? own ?? colors.foreground,
        focusRingColor: style?.focusRingColor,
        height: style?.moreHeight,
        borderRadius: style?.moreBorderRadius,
        textStyle: style?.moreTextStyle,
      ),
      child: ExcludeSemantics(
        excluding: semanticLabel != null,
        child: icon == null
            ? Text(text)
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: theme.spacingSm,
                children: [
                  RefractionIcon(icon!),
                  Flexible(child: Text(text)),
                ],
              ),
      ),
    );
  }
}
