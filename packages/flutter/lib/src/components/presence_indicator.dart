import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/refraction_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The specific presence state of the user.
enum RefractionPresenceStatus {
  /// User is active and online.
  online,

  /// User is inactive or signed out.
  offline,

  /// User is away from their device.
  away,

  /// User is currently busy.
  busy,

  /// User is in "Do Not Disturb" mode.
  dnd,
}

/// The size of the presence indicator dot.
enum RefractionPresenceSize {
  /// 8x8 pixels.
  sm,

  /// 10x10 pixels (default).
  md,

  /// 12x12 pixels.
  lg,
}

/// The look of a [RefractionPresenceIndicator].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionPresenceIndicatorStyle
    extends RefractionComponentStyle<RefractionPresenceIndicatorStyle> {
  /// The dots of single statuses.
  final Map<RefractionPresenceStatus, Color> dotColors;

  /// The width and height of the dot in single sizes.
  final Map<RefractionPresenceSize, double> dotSizes;

  /// The corners of the dot. It is a circle without them.
  final BorderRadius? dotBorderRadius;

  /// The room between the dot and the label.
  final double? gap;

  /// The label, on top of the theme's text.
  final TextStyle? textStyle;

  /// Creates a style. Everything is optional.
  const RefractionPresenceIndicatorStyle({
    this.dotColors = const {},
    this.dotSizes = const {},
    this.dotBorderRadius,
    this.gap,
    this.textStyle,
  });

  @override
  RefractionPresenceIndicatorStyle merge(
    RefractionPresenceIndicatorStyle? other,
  ) {
    if (other == null) return this;
    return RefractionPresenceIndicatorStyle(
      dotColors: {...other.dotColors, ...dotColors},
      dotSizes: {...other.dotSizes, ...dotSizes},
      dotBorderRadius: dotBorderRadius ?? other.dotBorderRadius,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
    );
  }
}

/// A small widget used to indicate a user's presence or availability status.
///
/// Can be displayed standalone or layered over an avatar. Supports showing
/// an optional text label alongside the status dot.
///
/// A screen reader reads the status when it comes to it. It is not told of each
/// change, or a list of people would never be silent.
///
/// ```dart
/// RefractionPresenceIndicator(
///   status: RefractionPresenceStatus.online,
///   showLabel: true,
/// )
/// ```
class RefractionPresenceIndicator extends StatelessWidget {
  /// The presence status to display.
  final RefractionPresenceStatus status;

  /// Whether to show the text label alongside the indicator. Defaults to false.
  final bool showLabel;

  /// Custom label text override. If null, the default label for [status] is used.
  final String? label;

  /// The size of the indicator dot. Defaults to [RefractionPresenceSize.md].
  final RefractionPresenceSize size;

  /// Optional custom color to override the default color for the given [status].
  final Color? customColor;

  /// The look of this one indicator. What it leaves out comes from the
  /// [RefractionPresenceIndicatorStyle] of the theme, and then from its tokens.
  final RefractionPresenceIndicatorStyle? style;

  const RefractionPresenceIndicator({
    super.key,
    required this.status,
    this.showLabel = false,
    this.label,
    this.size = RefractionPresenceSize.md,
    this.customColor,
    this.style,
  });

  /// The default labels for each status.
  static const Map<RefractionPresenceStatus, String> defaultLabels = {
    RefractionPresenceStatus.online: 'Online',
    RefractionPresenceStatus.offline: 'Offline',
    RefractionPresenceStatus.away: 'Away',
    RefractionPresenceStatus.busy: 'Busy',
    RefractionPresenceStatus.dnd: 'Do Not Disturb',
  };

  /// The color of each status in [colors], which the dots are drawn with.
  static Color colorFor(
    RefractionColors colors,
    RefractionPresenceStatus status,
  ) => switch (status) {
    RefractionPresenceStatus.online => colors.success,
    RefractionPresenceStatus.offline => colors.neutral,
    RefractionPresenceStatus.away => colors.warning,
    // The fill is a dark red on dark themes, where a dot of it is lost.
    RefractionPresenceStatus.busy ||
    RefractionPresenceStatus.dnd => colors.destructiveText,
  };

  /// One color for each status, whatever the theme.
  @Deprecated('The dots follow the theme: use colorFor')
  static const Map<RefractionPresenceStatus, Color> defaultColors = {
    RefractionPresenceStatus.online: Color(
      0xFF22C55E,
    ), // token-check: allow deprecated
    RefractionPresenceStatus.offline: Color(
      0xFF9CA3AF,
    ), // token-check: allow deprecated
    RefractionPresenceStatus.away: Color(
      0xFFEAB308,
    ), // token-check: allow deprecated
    RefractionPresenceStatus.busy: Color(
      0xFFEF4444,
    ), // token-check: allow deprecated
    RefractionPresenceStatus.dnd: Color(
      0xFFEF4444,
    ), // token-check: allow deprecated
  };

  /// The pixel dimension for each size.
  static const Map<RefractionPresenceSize, double> _sizeDimensions = {
    RefractionPresenceSize.sm: 8.0,
    RefractionPresenceSize.md: 10.0,
    RefractionPresenceSize.lg: 12.0,
  };

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final dotColor =
        customColor ??
        style?.dotColors[status] ??
        colorFor(theme.colors, status);
    final dotSize = style?.dotSizes[size] ?? _sizeDimensions[size]!;
    final displayText = label ?? defaultLabels[status]!;

    final dot = Container(
      width: dotSize,
      height: dotSize,
      decoration: BoxDecoration(
        color: dotColor,
        shape: style?.dotBorderRadius == null
            ? BoxShape.circle
            : BoxShape.rectangle,
        borderRadius: style?.dotBorderRadius,
      ),
    );

    if (!showLabel) {
      return Semantics(
        container: true,
        role: SemanticsRole.status,
        label: displayText,
        child: dot,
      );
    }

    return Semantics(
      container: true,
      role: SemanticsRole.status,
      label: displayText,
      // The label above says it once.
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot,
            SizedBox(width: style?.gap ?? theme.spacingXs * 1.5),
            Flexible(
              child: Text(
                displayText,
                // As wide as its longest line, so that the dot stays by it.
                textWidthBasis: TextWidthBasis.longestLine,
                style: theme.resolvedTypography.body
                    .copyWith(
                      color: theme.colors.mutedForeground,
                      height: 20 / 14,
                    )
                    .merge(style?.textStyle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
