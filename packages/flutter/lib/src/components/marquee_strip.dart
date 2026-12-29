import 'dart:math' as math;

import 'package:flutter/rendering.dart' show OrdinalSortKey;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionMarqueeStrip].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionMarqueeStripStyle
    extends RefractionComponentStyle<RefractionMarqueeStripStyle> {
  /// The band.
  final Color? background;

  /// The lines above and below the band.
  final Color? borderColor;

  /// Their width.
  final double? borderWidth;

  /// The room around the items. A moving strip uses only what is above and
  /// below, since its items run from one end to the other.
  final EdgeInsets? padding;

  /// The room between two items.
  final double? gap;

  /// The text of an item. What it leaves out comes from the theme.
  final TextStyle? itemStyle;

  /// The text of the label. What it leaves out comes from the theme.
  final TextStyle? labelStyle;

  /// How far in from an end a moving item fades.
  final double? fade;

  /// How far a moving item gets in a second. Without it and without [duration]
  /// one round takes 30 seconds.
  final double? speed;

  /// The time the items take to come round once, which takes the place of
  /// [speed]. A long row is then faster than a short one, and [Duration.zero]
  /// stands still.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionMarqueeStripStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.padding,
    this.gap,
    this.itemStyle,
    this.labelStyle,
    this.fade,
    this.speed,
    this.duration,
  });

  @override
  RefractionMarqueeStripStyle merge(RefractionMarqueeStripStyle? other) {
    if (other == null) return this;
    return RefractionMarqueeStripStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      itemStyle: other.itemStyle?.merge(itemStyle) ?? itemStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      fade: fade ?? other.fade,
      speed: speed ?? other.speed,
      // A speed of its own is not overruled by the time of a round behind it.
      duration: duration ?? (speed == null ? other.duration : null),
    );
  }
}

/// A band as wide as its place with a row of names or topics, which stands
/// still or moves slowly from one end to the other.
///
/// The items of a strip that stands still follow its [label] and go on to the
/// next line where they do not fit. With [scroll] they move, over and over.
/// They stop under the pointer, and stand still for someone who asked for less
/// motion. A screen reader reads them once.
///
/// ```dart
/// const RefractionMarqueeStrip(
///   label: 'Poured at',
///   items: ['Harbour Kitchen', 'Café Lumen', 'The Long Table'],
/// )
/// ```
class RefractionMarqueeStrip extends StatelessWidget {
  /// A small heading before the items, in capitals. A strip that scrolls does
  /// not show it.
  final String? label;

  /// The words to show, in order.
  final List<String> items;

  /// Whether the items move from one end to the other, over and over.
  final bool scroll;

  /// The look of this one strip. What it leaves out comes from the
  /// [RefractionMarqueeStripStyle] of the theme, and then from its tokens.
  final RefractionMarqueeStripStyle? style;

  /// Creates a [RefractionMarqueeStrip].
  const RefractionMarqueeStrip({
    super.key,
    this.label,
    required this.items,
    this.scroll = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final look = RefractionComponentStyle.resolve<RefractionMarqueeStripStyle>(
      context,
      style,
    );
    final itemStyle = type.body
        .copyWith(color: colors.foreground, fontWeight: FontWeight.w500)
        .merge(look?.itemStyle);
    final labelStyle = type.kicker
        .apply(letterSpacingFactor: 0.75)
        .copyWith(
          color: colors.mutedForeground,
          fontSize: type.caption.fontSize,
        )
        .merge(look?.labelStyle);
    final gap = look?.gap ?? theme.spacingXl;
    final padding =
        look?.padding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingLg,
          vertical: theme.spacingMd,
        );
    final lineWidth = look?.borderWidth ?? theme.lineWidth;
    final line = lineWidth > 0
        ? BorderSide(
            color: look?.borderColor ?? colors.border,
            width: lineWidth,
          )
        : BorderSide.none;
    final moves = scroll && !MediaQuery.disableAnimationsOf(context);

    return Container(
      width: double.infinity,
      padding: moves
          ? EdgeInsets.only(top: padding.top, bottom: padding.bottom)
          : padding,
      decoration: BoxDecoration(
        color: look?.background ?? colors.muted.withValues(alpha: 0.4),
        border: Border(top: line, bottom: line),
      ),
      child: moves
          ? _MovingItems(
              items: items,
              textStyle: itemStyle,
              gap: gap,
              fade: look?.fade ?? theme.spacingSm * 4,
              speed: look?.speed ?? 0,
              // Without a speed of its own, one round takes as long as on the
              // web, however long the strip is.
              duration:
                  look?.duration ?? (look?.speed == null ? _roundTime : null),
            )
          // Read in the order the items are written, also from right to left.
          : Semantics(
              container: true,
              explicitChildNodes: true,
              child: Wrap(
                spacing: gap,
                runSpacing: theme.spacingSm,
                children: [
                  if (label case final label? when !scroll)
                    _inOrder(
                      0,
                      Text(
                        label.toUpperCase(),
                        semanticsLabel: label,
                        style: labelStyle,
                        // On the line of the items, at any text size.
                        strutStyle: items.isEmpty
                            ? null
                            : StrutStyle.fromTextStyle(itemStyle),
                      ),
                    ),
                  for (final (index, item) in items.indexed)
                    _inOrder(index + 1, Text(item, style: itemStyle)),
                ],
              ),
            ),
    );
  }
}

/// The time of one round, where neither it nor a speed is given.
const _roundTime = Duration(seconds: 30);

/// A word of a still strip, which a screen reader comes to at this place.
Widget _inOrder(int place, Widget child) => Semantics(
  container: true,
  sortKey: OrdinalSortKey(place.toDouble()),
  child: child,
);

/// Two groups of the same items, one after the other, each at least as wide as
/// the strip. When the second is where the first one was, the strip goes back
/// by the width of a group, and nothing is seen of it.
class _MovingItems extends StatefulWidget {
  final List<String> items;
  final TextStyle textStyle;
  final double gap;
  final double fade;
  final double speed;
  final Duration? duration;

  const _MovingItems({
    required this.items,
    required this.textStyle,
    required this.gap,
    required this.fade,
    required this.speed,
    required this.duration,
  });

  @override
  State<_MovingItems> createState() => _MovingItemsState();
}

class _MovingItemsState extends State<_MovingItems>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final Ticker _ticker = createTicker(_move);
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    if (_ticker.isActive || widget.items.isEmpty) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _move(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final group = (position.maxScrollExtent + position.viewportDimension) / 2;
    if (group <= 0) return;
    final speed = switch (widget.duration?.inMicroseconds) {
      null => widget.speed,
      final round when round > 0 => group / round * 1e6,
      _ => 0.0,
    };
    _scroll.jumpTo((position.pixels + speed * seconds) % group);
  }

  @override
  void didUpdateWidget(_MovingItems oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.isEmpty) _ticker.stop();
    if (oldWidget.items.isEmpty) _start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Widget _group(double width) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: width),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final item in widget.items)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.gap / 2),
            child: Text(item, style: widget.textStyle, softWrap: false),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Semantics(
    // Read as one line that does not move, and only once.
    container: true,
    label: widget.items.join(', '),
    child: ExcludeSemantics(
      child: MouseRegion(
        onEnter: (_) => _ticker.stop(),
        onExit: (_) => _start(),
        // Nothing around a strip has to know that it moved.
        child: NotificationListener<ScrollNotification>(
          onNotification: (_) => true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final fade = width > 0 ? math.min(widget.fade / width, 0.5) : 0.0;
              final solid = widget.textStyle.color!.withValues(alpha: 1);
              final clear = solid.withValues(alpha: 0);
              return ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => LinearGradient(
                  colors: [clear, solid, solid, clear],
                  stops: [0, fade, 1 - fade, 1],
                ).createShader(bounds),
                child: Stack(
                  children: [
                    // As high as one line of the items, at any text size.
                    Opacity(
                      opacity: 0,
                      child: Text(' ', style: widget.textStyle),
                    ),
                    Positioned.fill(
                      child: ListView(
                        controller: _scroll,
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [_group(width), _group(width)],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
