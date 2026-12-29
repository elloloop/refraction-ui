import 'package:flutter/material.dart';

import '../internal/focus_ring.dart';
import '../internal/name_text.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Data for a single collaborator cursor.
class CursorData {
  /// Stays the same for a person, so that their cursor glides to its next place
  /// and keeps its color.
  final String id;

  /// Shown beside the arrow.
  final String name;

  /// From the left edge of the surface to the tip of the arrow.
  final double x;

  /// From the top edge of the surface to the tip of the arrow.
  final double y;

  /// The color of the arrow and of the name's label. Without one the person gets
  /// one of [cursorColors] that is free.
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

/// The color of each cursor, in the order of the list.
///
/// A person's own [CursorData.color] wins. Everybody else gets the free one of
/// [cursorColors] that is nearest to their place in the list, or the least used
/// one once all are taken.
///
/// [remembered] holds the color of everybody seen so far, by id. Pass the same
/// map each time, and people keep their color while others come and go, and get
/// it back when they return.
List<Color> assignCursorColors(
  List<CursorData> cursors, [
  Map<String, Color>? remembered,
]) {
  final uses = <int, int>{};
  int usesOf(Color color) => uses[color.toARGB32()] ?? 0;
  void take(Color color) => uses[color.toARGB32()] = usesOf(color) + 1;

  // Who has a color comes first, so that nobody new is given it.
  final kept = [
    for (final cursor in cursors) cursor.color ?? remembered?[cursor.id],
  ];
  kept.nonNulls.forEach(take);

  Color free(int index) {
    var best = cursorColors[index % cursorColors.length];
    for (var step = 1; step < cursorColors.length; step++) {
      final next = cursorColors[(index + step) % cursorColors.length];
      if (usesOf(next) < usesOf(best)) best = next;
    }
    take(best);
    remembered?[cursors[index].id] = best;
    return best;
  }

  return [for (final (index, color) in kept.indexed) color ?? free(index)];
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

  /// How long a cursor takes to its next position. Defaults to 100
  /// milliseconds.
  final Duration? duration;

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
    this.duration,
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
      duration: duration ?? other.duration,
    );
  }
}

/// The cursors of the other people on a surface: an arrow for each, in a color of
/// their own, with their name beside it.
///
/// Put it last in the [Stack] that holds the surface. The tip of each arrow is
/// at the `x` and `y` of its [CursorData], and a cursor glides to its next
/// place, or goes there at once for a person who asked for less motion. People
/// keep their color while others come and go.
///
/// Cursors never stand still, so a screen reader is not told of them. Say who is
/// here in another place as well, such as a row of avatars.
///
/// ```dart
/// Stack(
///   children: [
///     board,
///     const RefractionLiveCursors(
///       cursors: [
///         CursorData(id: 'maya', name: 'Maya', x: 252, y: 34),
///         CursorData(id: 'theo', name: 'Theo', x: 156, y: 214),
///       ],
///     ),
///   ],
/// )
/// ```
class RefractionLiveCursors extends StatefulWidget {
  /// One entry for each person.
  final List<CursorData> cursors;

  /// The look of these cursors. What it leaves out comes from the
  /// [RefractionLiveCursorsStyle] of the theme, and then from its tokens.
  final RefractionLiveCursorsStyle? style;

  /// Creates the cursors of [cursors].
  const RefractionLiveCursors({super.key, required this.cursors, this.style});

  @override
  State<RefractionLiveCursors> createState() => _RefractionLiveCursorsState();
}

class _RefractionLiveCursorsState extends State<RefractionLiveCursors> {
  /// The color of everybody seen so far.
  final _colors = <String, Color>{};

  @override
  Widget build(BuildContext context) {
    final colors = assignCursorColors(widget.cursors, _colors);
    // One person can be here twice, in two windows.
    final times = <String, int>{};
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Stack(
            children: [
              for (final (index, cursor) in widget.cursors.indexed)
                RefractionCursor(
                  key: ValueKey((
                    cursor.id,
                    times.update(cursor.id, (n) => n + 1, ifAbsent: () => 1),
                  )),
                  name: cursor.name,
                  x: cursor.x,
                  y: cursor.y,
                  color: colors[index],
                  style: widget.style,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One labeled cursor, for a [Stack] of your own. [RefractionLiveCursors] draws
/// one for each person.
class RefractionCursor extends StatelessWidget {
  /// Shown beside the arrow.
  final String name;

  /// From the left edge of the [Stack] to the tip of the arrow.
  final double x;

  /// From the top edge of the [Stack] to the tip of the arrow.
  final double y;

  /// The color of the arrow and of the name's label.
  final Color color;

  /// The look of this one cursor. What it leaves out comes from the
  /// [RefractionLiveCursorsStyle] of the theme, and then from its tokens.
  final RefractionLiveCursorsStyle? style;

  /// Creates a cursor with its tip at [x], [y].
  const RefractionCursor({
    super.key,
    required this.name,
    required this.x,
    required this.y,
    required this.color,
    this.style,
  });

  /// Black or white, whichever has the higher contrast on [color].
  Color get _ink => color.computeLuminance() > 0.179
      ? Colors
            .black // token-check: allow it must read on the person's color
      : Colors.white; // token-check: allow it must read on the person's color

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final arrow = style?.arrowSize ?? 20;
    return AnimatedPositioned(
      duration: motionOf(
        context,
        style?.duration ?? const Duration(milliseconds: 100),
      ),
      left: x,
      top: y,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        // The arrow points up and to the left in every language, so the name
        // belongs at its right.
        textDirection: TextDirection.ltr,
        children: [
          CustomPaint(
            size: Size.square(arrow),
            painter: _CursorArrowPainter(
              color,
              style?.arrowBorderColor ?? theme.colors.background,
            ),
          ),
          // Without a name there is nothing to label.
          if (name.isNotEmpty)
            Transform.translate(
              // Beside the foot of the arrow.
              offset: const Offset(0, -2),
              child: Container(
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
                      style?.borderRadius ??
                      BorderRadius.circular(theme.badgeRadius),
                  boxShadow: style?.shadow ?? theme.elevationMd,
                ),
                child: NameText(
                  name,
                  style: theme.resolvedTypography.caption
                      .copyWith(
                        height: 16 / 12,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.none,
                      )
                      .merge(style?.textStyle)
                      .copyWith(color: style?.foreground ?? _ink),
                ),
              ),
            ),
        ],
      ),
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
