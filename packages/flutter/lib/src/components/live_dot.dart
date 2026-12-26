import 'package:flutter/widgets.dart';

import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionLiveDot].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionLiveDotStyle
    extends RefractionComponentStyle<RefractionLiveDotStyle> {
  /// The dot and its halo.
  final Color? color;

  /// The dot's width and height.
  final double? size;

  /// The corners of the dot and its halo. It is a circle without them.
  final BorderRadius? borderRadius;

  /// One breath of the halo.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionLiveDotStyle({
    this.color,
    this.size,
    this.borderRadius,
    this.duration,
  });

  @override
  RefractionLiveDotStyle merge(RefractionLiveDotStyle? other) {
    if (other == null) return this;
    return RefractionLiveDotStyle(
      color: color ?? other.color,
      size: size ?? other.size,
      borderRadius: borderRadius ?? other.borderRadius,
      duration: duration ?? other.duration,
    );
  }
}

/// A small dot that breathes while something is live: recording, checking or
/// on a call, so an active state never looks frozen.
///
/// While [live], a halo behind the dot swells and fades. Where the platform
/// asks for reduced motion the halo holds still as a soft ring, so "live"
/// still looks different from a plain dot.
///
/// The dot is decorative by default, because the text beside it ("Recording")
/// says what it means. Give it a [label] when it stands alone.
///
/// ```dart
/// RefractionLiveDot(
///   color: context.refractionColors.destructiveText,
///   label: 'Recording',
/// )
/// ```
///
/// A fill of the theme that is made to lie under words can sink into a dark
/// surface as a dot: use `destructiveText` for a red one, and
/// `mutedForeground` for a grey one.
///
/// See also:
///
///  * [RefractionStatusBadge], a badge with this dot in front of its label.
class RefractionLiveDot extends StatefulWidget {
  /// The smallest [size], 6.
  static const double xs = 6;

  /// The usual [size], 8.
  static const double sm = 8;

  /// A larger [size], 10.
  static const double md = 10;

  /// The largest named [size], 12.
  static const double lg = 12;

  /// Whether something is live: draws the halo around the dot.
  final bool live;

  /// The dot's colour, from the theme. Defaults to [RefractionColors.success].
  final Color? color;

  /// The dot's width and height: [xs], [sm], [md], [lg] or a number of your
  /// own. Defaults to [sm]. The halo swells beyond it without taking space.
  final double? size;

  /// What a screen reader says. Leave it out when the text beside the dot
  /// already says what it means.
  final String? label;

  /// The look of this one dot. What it leaves out comes from the
  /// [RefractionLiveDotStyle] of the theme, and then from its tokens.
  final RefractionLiveDotStyle? style;

  /// Creates a dot that breathes while [live].
  const RefractionLiveDot({
    super.key,
    this.live = true,
    this.color,
    this.size,
    this.label,
    this.style,
  }) : assert(size == null || size > 0, 'size must be more than 0');

  @override
  State<RefractionLiveDot> createState() => _RefractionLiveDotState();
}

class _RefractionLiveDotState extends State<RefractionLiveDot>
    with SingleTickerProviderStateMixin {
  static const double _haloScale = 2;
  static const double _haloOpacity = 0.75;
  static const double _stillHaloScale = 1.5;
  static const double _stillHaloOpacity = 0.4;

  late final AnimationController _controller = AnimationController(vsync: this);

  /// The halo is gone for the last quarter of each breath.
  late final Animation<double> _breath = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.75, curve: Cubic(0, 0, 0.2, 1)),
  );

  bool _reduceMotion = false;
  RefractionLiveDotStyle? _style;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _matchMotion();
  }

  @override
  void didUpdateWidget(RefractionLiveDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _matchMotion();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _matchMotion() {
    _style = RefractionComponentStyle.resolve(context, widget.style);
    final duration = _style?.duration ?? const Duration(seconds: 1);
    final changed = duration != _controller.duration;
    _controller.duration = duration;
    final breathes = widget.live && !_reduceMotion;
    if (breathes && (changed || !_controller.isAnimating)) {
      _controller.repeat();
    } else if (!breathes) {
      _controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final color = widget.color ?? _style?.color ?? theme.colors.success;
    final corners = _style?.borderRadius;
    final face = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: corners == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: corners,
      ),
    );

    final dot = SizedBox.square(
      dimension: widget.size ?? _style?.size ?? theme.spacingSm,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          if (widget.live)
            _reduceMotion
                ? _halo(_stillHaloScale, _stillHaloOpacity, face)
                : AnimatedBuilder(
                    animation: _breath,
                    builder: (_, child) => _halo(
                      1 + (_haloScale - 1) * _breath.value,
                      _haloOpacity * (1 - _breath.value),
                      child!,
                    ),
                    child: face,
                  ),
          face,
        ],
      ),
    );

    final label = widget.label?.trim() ?? '';
    return label.isEmpty
        ? ExcludeSemantics(child: dot)
        : Semantics(container: true, image: true, label: label, child: dot);
  }

  Widget _halo(double scale, double opacity, Widget child) => Transform.scale(
    scale: scale,
    child: Opacity(opacity: opacity, child: child),
  );
}
