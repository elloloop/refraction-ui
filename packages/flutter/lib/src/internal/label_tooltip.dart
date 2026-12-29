import 'package:flutter/material.dart';

import '../components/placement.dart';
import '../theme/refraction_theme.dart';
import 'tooltip_host.dart';
import 'tooltip_look.dart';

/// Shows the name of a control that has no visible text: under a mouse, on a
/// long press, and while the keyboard's focus is on it. Escape hides it.
///
/// For the package's own widgets. A screen reader does not hear it, because the
/// control already has the same name.
class LabelTooltip extends StatelessWidget {
  final String label;

  /// Turns the tooltip off without rebuilding [child], which would lose its
  /// focus.
  final bool enabled;

  /// Opens the tooltip after the end of [child] instead of above it.
  final bool beside;

  /// How far the tooltip stands from [child]. Less than [TooltipLook.gap] for
  /// a child that is larger than what is drawn of it, so that the tooltip
  /// stands by what is seen.
  final double gap;

  /// Stands after the label in the tooltip, such as the keys that do the same.
  final Widget? trailing;

  final Widget child;

  const LabelTooltip({
    super.key,
    required this.label,
    required this.child,
    this.enabled = true,
    this.beside = false,
    this.trailing,
    this.gap = TooltipLook.gap,
  });

  /// Between the label and what trails it.
  static const double _trailingGap = 8;

  @override
  Widget build(BuildContext context) {
    final look = TooltipLook.of(context);
    final direction = Directionality.of(context);
    final trailing = this.trailing;
    final textStyle = context.refractionTheme.textStyle.merge(look.textStyle);
    return TooltipHost(
      look: look,
      enabled: enabled,
      gap: gap,
      text: label,
      content: Text.rich(
        TextSpan(
          text: label,
          children: [
            if (trailing != null)
              _Trailing(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: _trailingGap,
                  ),
                  child: trailing,
                ),
              ),
          ],
        ),
      ),
      textStyle: textStyle,
      side: !beside
          ? RefractionPlacement.top
          : direction == TextDirection.ltr
          ? RefractionPlacement.right
          : RefractionPlacement.left,
      child: child,
    );
  }
}

/// What stands after the label, without a part in what the text reads as.
class _Trailing extends WidgetSpan {
  const _Trailing({required super.child})
    : super(alignment: PlaceholderAlignment.middle);

  @override
  void computeToPlainText(
    StringBuffer buffer, {
    bool includeSemanticsLabels = true,
    bool includePlaceholders = true,
  }) {}
}
