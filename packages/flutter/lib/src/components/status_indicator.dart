import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/refraction_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The status type for the status indicator.
enum RefractionStatusType {
  /// It works.
  success,

  /// It does not work.
  error,

  /// It works, but needs attention.
  warning,

  /// Something to know.
  info,

  /// Still being worked out. The dot pulses.
  pending,

  /// Neither good nor bad, such as off.
  neutral,
}

/// The look of a [RefractionStatusIndicator].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionStatusIndicatorStyle
    extends RefractionComponentStyle<RefractionStatusIndicatorStyle> {
  /// The dots of single types.
  final Map<RefractionStatusType, Color> dotColors;

  /// The width and height of the dot.
  final double? dotSize;

  /// The corners of the dot. It is a circle without them.
  final BorderRadius? dotBorderRadius;

  /// The room between the dot and the label.
  final double? gap;

  /// The label, on top of the theme's text.
  final TextStyle? textStyle;

  /// How long the dot takes to fade and come back.
  final Duration? pulseDuration;

  /// Creates a style. Everything is optional.
  const RefractionStatusIndicatorStyle({
    this.dotColors = const {},
    this.dotSize,
    this.dotBorderRadius,
    this.gap,
    this.textStyle,
    this.pulseDuration,
  });

  @override
  RefractionStatusIndicatorStyle merge(RefractionStatusIndicatorStyle? other) {
    if (other == null) return this;
    return RefractionStatusIndicatorStyle(
      dotColors: {...other.dotColors, ...dotColors},
      dotSize: dotSize ?? other.dotSize,
      dotBorderRadius: dotBorderRadius ?? other.dotBorderRadius,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      pulseDuration: pulseDuration ?? other.pulseDuration,
    );
  }
}

/// A coloured dot with the status in words beside it, such as "Operational" or
/// "Slower than usual".
///
/// A screen reader hears the words when they change, also where [showLabel] is
/// false and only the dot is seen.
///
/// ```dart
/// RefractionStatusIndicator(
///   type: RefractionStatusType.success,
///   label: 'Operational',
/// )
/// ```
///
/// See also:
///
///  * [RefractionStatusBadge], a badge with a dot or an icon for a status.
///  * [RefractionPresenceIndicator], for what a person is doing.
class RefractionStatusIndicator extends StatelessWidget {
  /// The type of the status.
  final RefractionStatusType type;

  /// Optional text label. Takes precedence over [child].
  /// If both are omitted, a default label for the status type is shown.
  final String? label;

  /// Optional composable label content. Used when [label] is omitted.
  final Widget? child;

  /// Whether to show a pulse animation for the status dot.
  /// Defaults to true for [RefractionStatusType.pending].
  final bool? pulse;

  /// Whether to display the label next to the dot. Defaults to true.
  final bool showLabel;

  /// Optional custom text style for the label, on top of the theme's.
  final TextStyle? textStyle;

  /// The look of this one indicator. What it leaves out comes from the
  /// [RefractionStatusIndicatorStyle] of the theme, and then from its tokens.
  final RefractionStatusIndicatorStyle? style;

  const RefractionStatusIndicator({
    super.key,
    required this.type,
    this.label,
    this.child,
    this.pulse,
    this.showLabel = true,
    this.textStyle,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final color = style?.dotColors[type] ?? _getColor(theme.colors, type);
    final dotSize = style?.dotSize ?? theme.spacingSm;
    final String defaultLabel = _getDefaultLabel(type);

    // Derive the aria label
    String ariaLabel = defaultLabel;
    if (label != null) {
      ariaLabel = label!;
    } else if (child is Text) {
      ariaLabel = (child as Text).data ?? defaultLabel;
    }

    final bool shouldPulse = pulse ?? (type == RefractionStatusType.pending);

    Widget dot = Container(
      width: dotSize,
      height: dotSize,
      decoration: BoxDecoration(
        color: color,
        shape: style?.dotBorderRadius == null
            ? BoxShape.circle
            : BoxShape.rectangle,
        borderRadius: style?.dotBorderRadius,
      ),
    );

    if (shouldPulse) {
      dot = _PulseAnimator(
        duration: style?.pulseDuration ?? const Duration(seconds: 2),
        child: dot,
      );
    }

    Widget labelWidget = const SizedBox.shrink();
    if (showLabel) {
      final labelStyle = theme.resolvedTypography.body
          .copyWith(color: theme.colors.mutedForeground, height: 20 / 14)
          .merge(style?.textStyle)
          .merge(textStyle);
      labelWidget = child != null && label == null
          ? DefaultTextStyle.merge(style: labelStyle, child: child!)
          : Text(label ?? defaultLabel, style: labelStyle);
    }

    return Semantics(
      label: ariaLabel,
      // A status is live by itself on the web, and refuses to be told so as
      // well; elsewhere the live region is what gets it announced.
      role: kIsWeb ? SemanticsRole.status : null,
      liveRegion: !kIsWeb,
      container: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            dot,
            if (showLabel) SizedBox(width: style?.gap ?? theme.spacingXs * 1.5),
            if (showLabel) Flexible(child: labelWidget),
          ],
        ),
      ),
    );
  }

  Color _getColor(RefractionColors colors, RefractionStatusType type) =>
      switch (type) {
        RefractionStatusType.success => colors.success,
        // The fill is a dark red on dark themes, where a dot of it is lost.
        RefractionStatusType.error => colors.destructiveText,
        RefractionStatusType.warning => colors.warning,
        RefractionStatusType.info => colors.info,
        RefractionStatusType.pending => colors.pending,
        RefractionStatusType.neutral => colors.neutral,
      };

  String _getDefaultLabel(RefractionStatusType type) {
    switch (type) {
      case RefractionStatusType.success:
        return 'Success';
      case RefractionStatusType.error:
        return 'Error';
      case RefractionStatusType.warning:
        return 'Warning';
      case RefractionStatusType.info:
        return 'Info';
      case RefractionStatusType.pending:
        return 'Pending';
      case RefractionStatusType.neutral:
        return 'Neutral';
    }
  }
}

class _PulseAnimator extends StatefulWidget {
  /// How long a fade and the way back take.
  final Duration duration;

  final Widget child;

  const _PulseAnimator({required this.duration, required this.child});

  @override
  State<_PulseAnimator> createState() => _PulseAnimatorState();
}

class _PulseAnimatorState extends State<_PulseAnimator>
    with SingleTickerProviderStateMixin {
  /// The curve of each half of a pulse, the one a web page pulses with.
  static const _curve = Cubic(0.4, 0, 0.6, 1);

  late final _controller = AnimationController(vsync: this);
  late final _animation = Tween<double>(
    begin: 1.0,
    end: 0.5,
  ).animate(CurvedAnimation(parent: _controller, curve: _curve));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _matchMotion();
  }

  @override
  void didUpdateWidget(_PulseAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) _matchMotion();
  }

  void _matchMotion() {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.reset();
    } else {
      _controller.duration = widget.duration ~/ 2;
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _animation, child: widget.child);
  }
}
