import 'package:flutter/widgets.dart';
import '../theme/refraction_theme.dart';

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
///   color: context.refractionColors.destructive,
///   label: 'Recording',
/// )
/// ```
///
/// See also:
///
///  * [RefractionStatusBadge], a badge with this dot in front of its label.
class RefractionLiveDot extends StatefulWidget {
  /// Whether something is live: draws the halo around the dot.
  final bool live;

  /// The dot's colour, from the theme. Defaults to [RefractionColors.success].
  final Color? color;

  /// The dot's width and height. The halo swells beyond it without taking
  /// space.
  final double size;

  /// What a screen reader says. Leave it out when the text beside the dot
  /// already says what it means.
  final String? label;

  /// Creates a dot that breathes while [live].
  const RefractionLiveDot({
    super.key,
    this.live = true,
    this.color,
    this.size = 8,
    this.label,
  }) : assert(size > 0, 'size must be more than 0');

  @override
  State<RefractionLiveDot> createState() => _RefractionLiveDotState();
}

class _RefractionLiveDotState extends State<RefractionLiveDot>
    with SingleTickerProviderStateMixin {
  static const double _haloScale = 2;
  static const double _haloOpacity = 0.75;
  static const double _stillHaloScale = 1.5;
  static const double _stillHaloOpacity = 0.4;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  /// The halo is gone for the last quarter of each breath.
  late final Animation<double> _breath = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.75, curve: Cubic(0, 0, 0.2, 1)),
  );

  bool _reduceMotion = false;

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
    final breathes = widget.live && !_reduceMotion;
    if (breathes && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!breathes) {
      _controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.refractionColors.success;
    final circle = DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    final dot = SizedBox.square(
      dimension: widget.size,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          if (widget.live)
            _reduceMotion
                ? _halo(_stillHaloScale, _stillHaloOpacity, circle)
                : AnimatedBuilder(
                    animation: _breath,
                    builder: (_, child) => _halo(
                      1 + (_haloScale - 1) * _breath.value,
                      _haloOpacity * (1 - _breath.value),
                      child!,
                    ),
                    child: circle,
                  ),
          circle,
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
