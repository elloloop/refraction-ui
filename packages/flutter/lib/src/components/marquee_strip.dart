import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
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

  /// How far a moving item gets in a second.
  final double? speed;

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
    );
  }
}

/// RefractionMarqueeStrip — a full-width label + tag strip, optionally scrolling.
///
/// In static mode (scroll = false), items wrap naturally.
/// In scroll mode (scroll = true), items loop continuously. They stop under
/// the pointer, and stand still for someone who asked for less motion.
///
/// Mirrors the react-marquee-strip / astro-marquee-strip equivalents.
class RefractionMarqueeStrip extends StatelessWidget {
  /// Eyebrow label shown before the items (static mode only).
  final String? label;

  /// List of text items to display.
  final List<String> items;

  /// When true, items scroll continuously.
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
        .copyWith(color: colors.mutedForeground)
        .merge(look?.labelStyle);
    final gap = look?.gap ?? theme.spacingXl;
    final padding =
        look?.padding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingLg,
          vertical: theme.spacingMd,
        );
    final lineWidth = look?.borderWidth ?? theme.borderWidth;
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
              fade: look?.fade ?? theme.spacingXl,
              speed: look?.speed ?? 30,
            )
          : Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: gap,
              runSpacing: theme.spacingSm,
              children: [
                if (label case final label? when !scroll)
                  Text(
                    label.toUpperCase(),
                    semanticsLabel: label,
                    style: labelStyle,
                  ),
                for (final item in items) Text(item, style: itemStyle),
              ],
            ),
    );
  }
}

/// Two groups of the same items, one after the other, each at least as wide as
/// the strip. When the second is where the first one was, the strip goes back
/// by the width of a group, and nothing is seen of it.
class _MovingItems extends StatefulWidget {
  final List<String> items;
  final TextStyle textStyle;
  final double gap;
  final double fade;
  final double speed;

  const _MovingItems({
    required this.items,
    required this.textStyle,
    required this.gap,
    required this.fade,
    required this.speed,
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
    _scroll.jumpTo((position.pixels + widget.speed * seconds) % group);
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
