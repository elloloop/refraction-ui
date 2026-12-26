import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The visual primitive a [RefractionSkeleton] should mimic.
enum SkeletonShape {
  /// A short rounded rectangle suitable for placeholder text.
  ///
  /// Defaults the height to `16` if not supplied and uses a small corner
  /// radius.
  text,

  /// A circle. When only one of width/height is supplied the other is
  /// matched automatically so the shape stays round.
  circular,

  /// A generic rounded rectangle. The default value.
  rectangular,
}

/// The look of a [RefractionSkeleton] and a [RefractionSkeletonText].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionSkeletonStyle
    extends RefractionComponentStyle<RefractionSkeletonStyle> {
  /// The fill.
  final Color? color;

  /// The corners of a [SkeletonShape.rectangular] block.
  final BorderRadius? borderRadius;

  /// The corners of a line of text.
  final BorderRadius? textBorderRadius;

  /// The height of a line of text.
  final double? textHeight;

  /// The room between lines of text.
  final double? lineGap;

  /// One breath of the pulse.
  final Duration? pulseDuration;

  /// Creates a style. Everything is optional.
  const RefractionSkeletonStyle({
    this.color,
    this.borderRadius,
    this.textBorderRadius,
    this.textHeight,
    this.lineGap,
    this.pulseDuration,
  });

  @override
  RefractionSkeletonStyle merge(RefractionSkeletonStyle? other) {
    if (other == null) return this;
    return RefractionSkeletonStyle(
      color: color ?? other.color,
      borderRadius: borderRadius ?? other.borderRadius,
      textBorderRadius: textBorderRadius ?? other.textBorderRadius,
      textHeight: textHeight ?? other.textHeight,
      lineGap: lineGap ?? other.lineGap,
      pulseDuration: pulseDuration ?? other.pulseDuration,
    );
  }
}

/// A pulsing placeholder block used while real content is loading.
///
/// `RefractionSkeleton` is the Flutter version of the `RefractionSkeleton`
/// component shipped with the React and Astro Refraction UI
/// packages (a shadcn-equivalent pattern). Its opacity oscillates while
/// [animate] is `true`, and holds still where the platform asks for reduced
/// motion.
///
/// Pick a [shape] to match the content being replaced and supply [width]
/// and/or [height] explicitly:
///
/// ```dart
/// Row(children: [
///   RefractionSkeleton(shape: SkeletonShape.circular, width: 40),
///   const SizedBox(width: 12),
///   Expanded(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.start,
///       children: const [
///         RefractionSkeleton(shape: SkeletonShape.text, width: 120),
///         SizedBox(height: 6),
///         RefractionSkeleton(shape: SkeletonShape.text, width: 200),
///       ],
///     ),
///   ),
/// ]);
/// ```
///
/// See also:
///
///  * [RefractionSkeletonText], a convenience that builds a paragraph of
///    text-shaped skeletons.
class RefractionSkeleton extends StatefulWidget {
  /// The visual primitive to render. Defaults to [SkeletonShape.rectangular].
  final SkeletonShape shape;

  /// Optional fixed width. When omitted the skeleton expands to fill its
  /// parent constraints.
  final double? width;

  /// Optional fixed height. When omitted the skeleton expands to fill its
  /// parent constraints, except for [SkeletonShape.text] which defaults to
  /// `16`.
  final double? height;

  /// When `true`, the opacity pulses to communicate loading. Set to `false`
  /// for static placeholders (for example, in golden tests).
  final bool animate;

  /// The colour of the block. Defaults to a faint, see-through
  /// [RefractionColors.mutedForeground], which shows on every surface.
  final Color? color;

  /// The look of this one skeleton. What it leaves out comes from the
  /// [RefractionSkeletonStyle] of the theme, and then from its tokens.
  final RefractionSkeletonStyle? style;

  /// Creates a skeleton placeholder.
  const RefractionSkeleton({
    super.key,
    this.shape = SkeletonShape.rectangular,
    this.width,
    this.height,
    this.animate = true,
    this.color,
    this.style,
  });

  @override
  State<RefractionSkeleton> createState() => _RefractionSkeletonState();
}

class _RefractionSkeletonState extends State<RefractionSkeleton>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  late final _opacity = Tween<double>(
    begin: 0.4,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  RefractionSkeletonStyle? _style;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _matchMotion();
  }

  @override
  void didUpdateWidget(RefractionSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _matchMotion();
  }

  void _matchMotion() {
    _style = RefractionComponentStyle.resolve(context, widget.style);
    final pulses =
        widget.animate &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (!pulses) {
      _controller.value = 1.0;
      return;
    }
    // A breath is there and back.
    final half = (_style?.pulseDuration ?? const Duration(seconds: 2)) ~/ 2;
    if (_controller.isAnimating && _controller.duration == half) return;
    _controller.duration = half;
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final color =
        widget.color ??
        _style?.color ??
        theme.colors.mutedForeground.withValues(alpha: 0.14);
    var width = widget.width;
    var height = widget.height;
    final Decoration decoration;
    switch (widget.shape) {
      case SkeletonShape.circular:
        width ??= height;
        height ??= width;
        decoration = ShapeDecoration(
          color: color,
          shape: const StadiumBorder(),
        );
      case SkeletonShape.text:
        height ??= _style?.textHeight ?? theme.spacingLg;
        decoration = BoxDecoration(
          color: color,
          borderRadius:
              _style?.textBorderRadius ??
              BorderRadius.circular(theme.radiusSm / 2),
        );
      case SkeletonShape.rectangular:
        decoration = BoxDecoration(
          color: color,
          borderRadius:
              _style?.borderRadius ?? BorderRadius.circular(theme.radiusMd),
        );
    }

    return FadeTransition(
      opacity: _opacity,
      child: Container(width: width, height: height, decoration: decoration),
    );
  }
}

/// A column of [RefractionSkeleton]s sized like a paragraph of text.
///
/// Each line uses an organic, varied width so the placeholder block does
/// not look unnaturally rectangular while loading.
///
/// ```dart
/// const RefractionSkeletonText(lines: 4);
/// ```
class RefractionSkeletonText extends StatelessWidget {
  /// The number of skeleton lines to render. Defaults to `3`.
  final int lines;

  /// When `true`, each line pulses; see [RefractionSkeleton.animate].
  final bool animate;

  /// The look of these lines. What it leaves out comes from the
  /// [RefractionSkeletonStyle] of the theme, and then from its tokens.
  final RefractionSkeletonStyle? style;

  /// Creates a paragraph of text-shaped skeletons.
  const RefractionSkeletonText({
    super.key,
    this.lines = 3,
    this.animate = true,
    this.style,
  });

  /// The parts of the full width, so that the lines look like written text.
  static const _widths = [1.0, 0.92, 0.85, 0.96, 0.78, 0.88, 0.94, 0.82];

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final gap = RefractionComponentStyle.resolve(context, style)?.lineGap;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 200.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: gap ?? theme.spacingSm,
          children: [
            for (var i = 0; i < lines; i++)
              RefractionSkeleton(
                shape: SkeletonShape.text,
                width: width * _widths[i % _widths.length],
                animate: animate,
                style: style,
              ),
          ],
        );
      },
    );
  }
}
