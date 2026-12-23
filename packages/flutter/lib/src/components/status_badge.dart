import 'package:flutter/widgets.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'live_dot.dart';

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
  /// The status in words.
  final String label;

  /// The badge's colours. The default is the outline, on which a coloured dot
  /// can be seen.
  final RefractionBadgeVariant variant;

  /// A decorative icon in front of the label. It takes the label's colour.
  final Widget? icon;

  /// The colour of the dot, from the theme. While [pulsing] it defaults to
  /// [RefractionColors.pending].
  final Color? dotColor;

  /// Whether the status is still being worked out: draws a breathing dot.
  final bool pulsing;

  /// Creates a badge that says a status in a word.
  const RefractionStatusBadge({
    super.key,
    required this.label,
    this.variant = RefractionBadgeVariant.outline,
    this.icon,
    this.dotColor,
    this.pulsing = false,
  });

  static const double _iconSize = 12;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    Widget? leading;
    if (pulsing) {
      leading = RefractionLiveDot(
        color: dotColor ?? context.refractionColors.pending,
      );
    } else if (icon != null) {
      leading = ExcludeSemantics(
        // The badge sets the label's colour, and the icon follows it.
        child: Builder(
          builder: (context) => IconTheme.merge(
            data: IconThemeData(
              size: _iconSize,
              color: DefaultTextStyle.of(context).style.color,
            ),
            child: icon,
          ),
        ),
      );
    } else if (dotColor != null) {
      leading = RefractionLiveDot(live: false, color: dotColor);
    }

    return RefractionBadge(
      variant: variant,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading, const SizedBox(width: _gap)],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
