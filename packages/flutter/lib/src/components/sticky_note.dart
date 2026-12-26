import 'package:flutter/material.dart';
import '../internal/field_text.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_category_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Available colors for a sticky note.
enum StickyNoteColor {
  yellow(3),
  pink(4),
  blue(5),
  green(6),
  purple(8),
  orange(7);

  const StickyNoteColor(this._category);

  /// Its place among the [RefractionCategoryColors] of the theme.
  final int _category;
}

/// The look of a [RefractionStickyNote]. What a field leaves out comes from the
/// theme's tokens.
class RefractionStickyNoteStyle
    extends RefractionComponentStyle<RefractionStickyNoteStyle> {
  /// The paper.
  final Color? background;

  /// The text and the author.
  final Color? foreground;

  /// The hairline at the edge, which parts notes that overlap.
  final Color? borderColor;

  /// The hairline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadows around the note.
  final List<BoxShadow>? shadow;

  /// The ring around the note while its text is edited.
  final Color? focusRingColor;

  /// The room around the text.
  final EdgeInsetsGeometry? padding;

  /// The room between the text and the author.
  final double? gap;

  /// The narrowest a note gets. Defaults to 160.
  final double? minWidth;

  /// The shortest a note gets. Defaults to 120.
  final double? minHeight;

  /// The widest a note gets. One placed by its x and y stops at 240 by default;
  /// any other fills the room it is given.
  final double? maxWidth;

  /// The text, on top of the theme's body text. Its color is [foreground].
  final TextStyle? textStyle;

  /// The author, on top of the theme's caption. Its color is [foreground].
  final TextStyle? authorStyle;

  /// Corrections for single colors.
  final Map<StickyNoteColor, RefractionStickyNoteStyle> colors;

  /// Creates a style. Everything is optional.
  const RefractionStickyNoteStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.focusRingColor,
    this.padding,
    this.gap,
    this.minWidth,
    this.minHeight,
    this.maxWidth,
    this.textStyle,
    this.authorStyle,
    this.colors = const {},
  });

  @override
  RefractionStickyNoteStyle merge(RefractionStickyNoteStyle? other) {
    if (other == null) return this;
    return RefractionStickyNoteStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      minWidth: minWidth ?? other.minWidth,
      minHeight: minHeight ?? other.minHeight,
      maxWidth: maxWidth ?? other.maxWidth,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      authorStyle: other.authorStyle?.merge(authorStyle) ?? authorStyle,
      colors: colors.isEmpty ? other.colors : colors,
    );
  }

  /// The style of one note: its color's corrections, then the fields that hold
  /// for every one.
  RefractionStickyNoteStyle of(StickyNoteColor color) =>
      colors[color]?.merge(this) ?? this;
}

/// StickyNote — a draggable colored note for whiteboard / canvas surfaces.
class RefractionStickyNote extends StatefulWidget {
  /// Color variant of the sticky note.
  final StickyNoteColor color;

  /// Text content of the note.
  final String? text;

  /// Called when the text changes (makes text editable via a TextField).
  final ValueChanged<String>? onTextChange;

  /// Optional author name shown in the note footer.
  final String? author;

  /// Absolute x position in pixels (for board/canvas placement).
  final double? x;

  /// Absolute y position in pixels (for board/canvas placement).
  final double? y;

  /// Whether the note can be dragged. Requires `onMove` to receive updates.
  final bool draggable;

  /// Called with the new position after a drag update.
  final ValueChanged<Offset>? onMove;

  /// Optional custom child widget to display inside the note.
  final Widget? child;

  /// The look of this one note. What it leaves out comes from the
  /// [RefractionStickyNoteStyle] of the theme, and then from its tokens.
  final RefractionStickyNoteStyle? style;

  const RefractionStickyNote({
    super.key,
    this.color = StickyNoteColor.yellow,
    this.text,
    this.onTextChange,
    this.author,
    this.x,
    this.y,
    this.draggable = false,
    this.onMove,
    this.child,
    this.style,
  });

  @override
  State<RefractionStickyNote> createState() => _RefractionStickyNoteState();
}

class _RefractionStickyNoteState extends State<RefractionStickyNote> {
  double _startX = 0.0;
  double _startY = 0.0;
  bool _dragging = false;
  bool _editing = false;

  void _drag(bool dragging) {
    if (mounted) setState(() => _dragging = dragging);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final own = widget.style?.of(widget.color);
    final themed = theme.componentStyle<RefractionStickyNoteStyle>()?.of(
      widget.color,
    );
    final style = own?.merge(themed) ?? themed;
    final paper = RefractionCategoryColors.of(context, widget.color._category);
    final foreground = style?.foreground ?? paper.foreground;
    final textStyle = theme.resolvedTypography.body
        .merge(style?.textStyle)
        .copyWith(color: foreground);
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusMd);
    final borderWidth = style?.borderWidth ?? theme.borderWidth;
    final placed = widget.x != null && widget.y != null;

    Widget note = Container(
      constraints: BoxConstraints(
        minWidth: style?.minWidth ?? 160,
        minHeight: style?.minHeight ?? 120,
        // On a canvas nothing else keeps a long line from running on.
        maxWidth: style?.maxWidth ?? (placed ? 240 : double.infinity),
      ).normalize(),
      padding: style?.padding ?? EdgeInsets.all(theme.spacingLg),
      decoration: BoxDecoration(
        color: style?.background ?? paper.wash,
        borderRadius: radius,
        border: borderWidth > 0
            ? Border.all(
                color:
                    style?.borderColor ??
                    theme.colors.foreground.withValues(alpha: 0.08),
                width: borderWidth,
              )
            : null,
        boxShadow: style?.shadow ?? theme.elevationMd,
      ),
      // Never null: a box that comes and goes would rebuild the field in it,
      // and the text being typed would be lost.
      foregroundDecoration:
          focusRing(
            shown: _editing,
            color: style?.focusRingColor ?? theme.colors.ring,
            width: theme.focusRingWidth,
            borderRadius: radius,
          ) ??
          const BoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // The author stays at the foot of a note with little text.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: widget.onTextChange != null
                ? Focus(
                    canRequestFocus: false,
                    skipTraversal: true,
                    onFocusChange: (focused) =>
                        setState(() => _editing = focused),
                    child: _StickyNoteTextArea(
                      text: widget.text ?? '',
                      onTextChange: widget.onTextChange,
                      textStyle: textStyle,
                    ),
                  )
                : widget.child ?? Text(widget.text ?? '', style: textStyle),
          ),
          if (widget.author != null)
            Padding(
              padding: EdgeInsets.only(top: style?.gap ?? theme.spacingSm),
              // Smaller than the text, never fainter: it must read on the paper.
              child: Text(
                widget.author!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.resolvedTypography.caption
                    .copyWith(fontWeight: FontWeight.w500)
                    .merge(style?.authorStyle)
                    .copyWith(color: foreground),
              ),
            ),
        ],
      ),
    );

    if (widget.draggable && widget.onMove != null) {
      note = MouseRegion(
        cursor: _dragging
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab,
        child: GestureDetector(
          onPanStart: (details) {
            _startX = widget.x ?? 0.0;
            _startY = widget.y ?? 0.0;
            _drag(true);
          },
          onPanUpdate: (details) {
            _startX += details.delta.dx;
            _startY += details.delta.dy;
            widget.onMove?.call(Offset(_startX, _startY));
          },
          onPanEnd: (_) => _drag(false),
          onPanCancel: () => _drag(false),
          child: note,
        ),
      );
    }

    return placed
        ? Positioned(left: widget.x, top: widget.y, child: note)
        : note;
  }
}

class _StickyNoteTextArea extends StatefulWidget {
  final String text;
  final ValueChanged<String>? onTextChange;
  final TextStyle textStyle;

  const _StickyNoteTextArea({
    required this.text,
    required this.onTextChange,
    required this.textStyle,
  });

  @override
  State<_StickyNoteTextArea> createState() => _StickyNoteTextAreaState();
}

class _StickyNoteTextAreaState extends State<_StickyNoteTextArea> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void didUpdateWidget(covariant _StickyNoteTextArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) {
      _controller.text = widget.text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      style: fieldText(widget.textStyle),
      cursorColor: widget.textStyle.color,
      decoration: InputDecoration(
        hintText: 'Type a note…',
        hintStyle: fieldText(widget.textStyle).copyWith(
          color: widget.textStyle.color?.withValues(alpha: 0.75),
        ),
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
      onChanged: widget.onTextChange,
    );
  }
}
