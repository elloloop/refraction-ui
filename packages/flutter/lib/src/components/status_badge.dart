import 'package:flutter/widgets.dart';

import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'live_dot.dart';

/// The look of what a [RefractionStatusBadge] puts in front of its label. The
/// pill itself is a [RefractionBadge] and takes a [RefractionBadgeStyle].
///
/// What a field leaves out comes from the theme's tokens.
class RefractionStatusBadgeStyle
    extends RefractionComponentStyle<RefractionStatusBadgeStyle> {
  /// The room between the mark and the label.
  final double? gap;

  /// The room before the mark, also where the badge has a padding of its own.
  /// Defaults to a little less than after the label, so that the mark sits as
  /// deep in the round end as the text does.
  final double? paddingStart;

  /// The width and height of the icon.
  final double? iconSize;

  /// The width and height of the dot. Defaults to that of a
  /// [RefractionLiveDot].
  final double? dotSize;

  /// The look of the pill, before the [RefractionBadgeStyle] of the theme.
  final RefractionBadgeStyle? badge;

  /// Creates a style. Everything is optional.
  const RefractionStatusBadgeStyle({
    this.gap,
    this.paddingStart,
    this.iconSize,
    this.dotSize,
    this.badge,
  });

  @override
  RefractionStatusBadgeStyle merge(RefractionStatusBadgeStyle? other) {
    if (other == null) return this;
    return RefractionStatusBadgeStyle(
      gap: gap ?? other.gap,
      paddingStart: paddingStart ?? other.paddingStart,
      iconSize: iconSize ?? other.iconSize,
      dotSize: dotSize ?? other.dotSize,
      badge: badge?.merge(other.badge) ?? other.badge,
    );
  }
}

/// A badge with a leading dot or icon for a status in a word: the "Allowed",
/// "Off" and "Checking…" of setup and permission screens.
///
/// The [label] is always shown, so the status is never told by colour alone.
/// At most one mark sits in front of it:
///
///  * while [pulsing], a breathing dot, also when there is an [icon];
///  * otherwise the [icon], if there is one;
///  * otherwise a still dot in [dotColor], if it is given.
///
/// ```dart
/// RefractionStatusBadge(
///   label: 'Allowed',
///   dotColor: context.refractionColors.success,
/// )
///
/// RefractionStatusBadge(label: 'Checking…', pulsing: true)
/// ```
///
/// See also:
///
///  * [RefractionBadge], which draws the pill.
///  * [RefractionStatusIndicator], a dot with a label and no pill.
class RefractionStatusBadge extends StatelessWidget {
  /// The status in words. Spaces at its ends are left out.
  final String label;

  /// The badge's colours. The default is the outline, on which a coloured dot
  /// can be seen.
  final RefractionBadgeVariant variant;

  /// A decorative icon in front of the label. It takes the label's colour.
  final Widget? icon;

  /// The colour of the dot, from the theme. While [pulsing] it defaults to
  /// [RefractionColors.pending], and on a coloured fill to the label's colour.
  final Color? dotColor;

  /// Whether the status is still being worked out: draws a breathing dot.
  final bool pulsing;

  /// The look of this one badge. What it leaves out comes from the
  /// [RefractionStatusBadgeStyle] of the theme, and then from its tokens.
  final RefractionStatusBadgeStyle? style;

  /// Creates a badge that says a status in a word.
  const RefractionStatusBadge({
    super.key,
    required this.label,
    this.variant = RefractionBadgeVariant.outline,
    this.icon,
    this.dotColor,
    this.pulsing = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final gap = style?.gap ?? theme.spacingXs * 1.5;
    final icon = this.icon;
    // The destructive fill is a dark red on dark themes, where a dot of it is
    // lost: the dot has the colour of destructive words.
    final dotColor = this.dotColor == theme.colors.destructive
        ? theme.colors.destructiveText
        : this.dotColor;
    Widget? leading;
    if (pulsing) {
      leading = Builder(
        builder: (context) => RefractionLiveDot(
          color:
              dotColor ??
              switch (variant) {
                RefractionBadgeVariant.outline ||
                RefractionBadgeVariant.secondary => theme.colors.pending,
                // The usual orange would be lost on a coloured fill.
                _ => DefaultTextStyle.of(context).style.color,
              },
          size: style?.dotSize,
        ),
      );
    } else if (icon != null) {
      leading = ExcludeSemantics(
        // The badge sets the label's colour, and the icon follows it.
        child: Builder(
          builder: (context) => IconTheme.merge(
            data: IconThemeData(
              size: style?.iconSize ?? theme.spacingMd,
              color: DefaultTextStyle.of(context).style.color,
            ),
            child: icon,
          ),
        ),
      );
    } else if (dotColor != null) {
      leading = RefractionLiveDot(
        live: false,
        color: dotColor,
        size: style?.dotSize,
      );
    }

    return RefractionBadge(
      variant: variant,
      // Read in place: a list of them would otherwise be read out as it loads.
      announced: false,
      style: RefractionBadgeStyle(
        padding: leading == null ? null : _tucked(context, style),
      ).merge(style?.badge),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading, SizedBox(width: gap)],
          Flexible(
            child: Text(
              label.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// The padding of a badge with a mark, which looks further from a round end
  /// than a letter does. Null where the one of the badge's style holds.
  EdgeInsetsGeometry? _tucked(
    BuildContext context,
    RefractionStatusBadgeStyle? style,
  ) {
    final theme = context.refractionTheme;
    final padding = RefractionBadgeStyle.resolve(
      context,
      style?.badge,
      variant,
    )?.padding;
    final start = style?.paddingStart;
    if (padding != null && start == null) return null;
    final direction = Directionality.of(context);
    final around =
        padding?.resolve(direction) ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingXs * 2.25,
          vertical: theme.spacingXs / 2,
        );
    return EdgeInsetsDirectional.fromSTEB(
      start ?? theme.spacingXs * 1.75,
      around.top,
      direction == TextDirection.ltr ? around.right : around.left,
      around.bottom,
    );
  }
}
