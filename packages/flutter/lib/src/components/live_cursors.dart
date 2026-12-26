import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Data for a single collaborator cursor.
class CursorData {
  final String id;
  final String name;
  final double x;
  final double y;
  final Color? color;

  const CursorData({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    this.color,
  });
}

/// A fixed palette of 8 colors for collaborator cursors. A person keeps one
/// color in every theme and on every screen, so these are not theme colors.
const List<Color> cursorColors = [
  Color(0xFFE94560), // red; token-check: allow a person's own color
  Color(0xFFF57C00), // orange; token-check: allow a person's own color
  Color(0xFFF9C840), // yellow; token-check: allow a person's own color
  Color(0xFF4CAF50), // green; token-check: allow a person's own color
  Color(0xFF00ACC1), // cyan; token-check: allow a person's own color
  Color(0xFF5C6BC0), // indigo; token-check: allow a person's own color
  Color(0xFFAB47BC), // purple; token-check: allow a person's own color
  Color(0xFFEC407A), // pink; token-check: allow a person's own color
];

/// Assign a stable color to a cursor.
Color assignCursorColor(String id, [int? index]) {
  if (index != null) {
    return cursorColors[index % cursorColors.length];
  }

  // djb2 hash — deterministic, no side-effects
  int hash = 5381;
  for (int i = 0; i < id.codeUnits.length; i++) {
    hash = (((hash << 5) + hash) ^ id.codeUnitAt(i)) & 0xFFFFFFFF;
  }
  return cursorColors[hash % cursorColors.length];
}

/// The look of a [RefractionLiveCursors]. What a field leaves out comes from the theme's
/// tokens.
class RefractionLiveCursorsStyle
    extends RefractionComponentStyle<RefractionLiveCursorsStyle> {
  /// The name. Defaults to black or white, whichever reads better on the color
  /// of the cursor.
  final Color? foreground;

  /// The line around the arrow, which keeps it clear of what it is over.
  final Color? arrowBorderColor;

  /// The width and height of the arrow. Defaults to 20.
  final double? arrowSize;

  /// The corners of the name label.
  final BorderRadius? borderRadius;

  /// The room around the name.
  final EdgeInsetsGeometry? padding;

  /// The width at which a long name is cut short. Defaults to 192.
  final double? maxWidth;

  /// The shadows around the label.
  final List<BoxShadow>? shadow;

  /// The name, on top of the theme's caption. Its color is [foreground].
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionLiveCursorsStyle({
    this.foreground,
    this.arrowBorderColor,
    this.arrowSize,
    this.borderRadius,
    this.padding,
    this.maxWidth,
    this.shadow,
    this.textStyle,
  });

  @override
  RefractionLiveCursorsStyle merge(RefractionLiveCursorsStyle? other) {
    if (other == null) return this;
    return RefractionLiveCursorsStyle(
      foreground: foreground ?? other.foreground,
      arrowBorderColor: arrowBorderColor ?? other.arrowBorderColor,
      arrowSize: arrowSize ?? other.arrowSize,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      maxWidth: maxWidth ?? other.maxWidth,
      shadow: shadow ?? other.shadow,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
    );
  }
}

/// LiveCursors — an overlay that renders collaborator cursors on a surface.
///
/// The tip of each arrow is at the `x` and `y` of its [CursorData].
class RefractionLiveCursors extends StatelessWidget {
  /// Array of collaborator cursor data to render.
  final List<CursorData> cursors;

  /// The look of these cursors. What it leaves out comes from the
  /// [RefractionLiveCursorsStyle] of the theme, and then from its tokens.
  final RefractionLiveCursorsStyle? style;

  const RefractionLiveCursors({super.key, required this.cursors, this.style});

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, this.style);
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (index, cursor) in cursors.indexed)
              Positioned(
                left: cursor.x,
                top: cursor.y,
                child: _Cursor(
                  name: cursor.name,
                  color: cursor.color ?? assignCursorColor(cursor.id, index),
                  style: style,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One arrow with its name below.
class _Cursor extends StatelessWidget {
  final String name;
  final Color color;
  final RefractionLiveCursorsStyle? style;

  const _Cursor({required this.name, required this.color, required this.style});

  /// Black or white, whichever has the higher contrast on [color].
  Color get _ink => color.computeLuminance() > 0.179
      ? Colors
            .black // token-check: allow it must read on the person's color
      : Colors.white; // token-check: allow it must read on the person's color

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final arrow = style?.arrowSize ?? 20;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(arrow),
          painter: _CursorArrowPainter(
            color,
            style?.arrowBorderColor ?? theme.colors.background,
          ),
        ),
        Container(
          // Beside the foot of the arrow.
          margin: EdgeInsets.only(left: arrow * 0.6),
          constraints: BoxConstraints(maxWidth: style?.maxWidth ?? 192),
          padding:
              style?.padding ??
              EdgeInsets.symmetric(
                horizontal: theme.spacingSm,
                vertical: theme.spacingXs / 2,
              ),
          decoration: BoxDecoration(
            color: color,
            borderRadius:
                style?.borderRadius ?? BorderRadius.circular(theme.radiusPill),
            boxShadow: style?.shadow ?? theme.elevationMd,
          ),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.resolvedTypography.caption
                .copyWith(
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                )
                .merge(style?.textStyle)
                .copyWith(color: style?.foreground ?? _ink),
          ),
        ),
      ],
    );
  }
}

class _CursorArrowPainter extends CustomPainter {
  final Color color;
  final Color borderColor;

  const _CursorArrowPainter(this.color, this.borderColor);

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn for a box of 20, its tip in the corner.
    canvas.scale(size.width / 20, size.height / 20);
    final path = Path()
      ..lineTo(14, 7.5)
      ..lineTo(7.5, 9.5)
      ..lineTo(5, 16)
      ..close();

    // The line lies under the fill, so it does not eat into the arrow.
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CursorArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.borderColor != borderColor;
}
