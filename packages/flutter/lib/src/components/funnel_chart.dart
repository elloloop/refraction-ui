import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../internal/funnel_math.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// One step of a [RefractionFunnelChart].
@immutable
class RefractionFunnelStep {
  /// The step's name.
  final String label;

  /// A second line under the name.
  final String? description;

  /// How many reached this step.
  final num value;

  /// Creates a step.
  const RefractionFunnelStep({
    required this.label,
    required this.value,
    this.description,
  }) : assert(value >= 0, 'value must not be negative');
}

/// A vertical conversion funnel: one bar per step, filled to its share of the
/// first step, with what continued and what was lost between two steps.
///
/// Every figure is text, so a screen reader reads the funnel as a list.
///
/// ```dart
/// RefractionFunnelChart(
///   steps: const [
///     RefractionFunnelStep(label: 'Visitors', value: 12500),
///     RefractionFunnelStep(label: 'Sign-ups', value: 3100),
///     RefractionFunnelStep(label: 'Purchases', value: 420),
///   ],
/// )
/// ```
class RefractionFunnelChart extends StatelessWidget {
  /// The steps, top first.
  final List<RefractionFunnelStep> steps;

  /// Writes a count. Commas between the thousands by default.
  final String Function(num value)? formatValue;

  /// Writes a percent from 0 to 100. One decimal by default.
  final String Function(double percent)? formatPercent;

  /// The smallest bar width in percent, so that a tiny step stays visible.
  final double minBarPercent;

  /// The text for a step's share of the first step.
  final String Function(String percent) shareLabel;

  /// The text for how many continued to the next step.
  final String Function(String percent) conversionLabel;

  /// The text for how many were lost before the next step.
  final String Function(String count) droppedLabel;

  /// The text for how many more the next step has, where it grows.
  final String Function(String count) gainedLabel;

  /// Names the whole chart for a screen reader.
  final String semanticLabel;

  /// Creates a funnel.
  const RefractionFunnelChart({
    super.key,
    required this.steps,
    this.formatValue,
    this.formatPercent,
    this.minBarPercent = 6,
    this.shareLabel = _share,
    this.conversionLabel = _conversion,
    this.droppedLabel = _dropped,
    this.gainedLabel = _gained,
    this.semanticLabel = 'Funnel',
  }) : assert(
         minBarPercent >= 0 && minBarPercent <= 100,
         'minBarPercent is a percent',
       );

  static String _share(String percent) => '$percent of top';
  static String _conversion(String percent) => '$percent continue';
  static String _dropped(String count) => '−$count dropped';
  static String _gained(String count) => '+$count added';

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final value = formatValue ?? groupThousands;
    final percent = formatPercent ?? (p) => '${p.toStringAsFixed(1)}%';
    final figures = funnelFigures([
      for (final step in steps) step.value,
    ], minBarPercent);

    return Semantics(
      role: SemanticsRole.list,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < steps.length; i++)
            Semantics(
              role: SemanticsRole.listItem,
              container: true,
              explicitChildNodes: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MergeSemantics(
                    child: _Bar(
                      step: steps[i],
                      value: value(steps[i].value),
                      share: shareLabel(percent(figures[i].shareOfTop)),
                      barPercent: figures[i].barPercent,
                    ),
                  ),
                  if (figures[i].conversion case final conversion?)
                    _transition(
                      theme,
                      conversionLabel(percent(conversion)),
                      figures[i].dropped!,
                      value,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _transition(
    RefractionThemeData theme,
    String conversion,
    num dropped,
    String Function(num) value,
  ) {
    final style = theme.textStyle.copyWith(
      color: theme.colors.mutedForeground,
      fontSize: 11,
    );
    final strong = style.copyWith(fontWeight: FontWeight.w600);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 0, 6),
        child: Wrap(
          spacing: 8,
          children: [
            Text(
              conversion,
              style: strong.copyWith(color: theme.colors.success),
            ),
            ExcludeSemantics(child: Text('·', style: style)),
            Text(
              dropped < 0
                  ? gainedLabel(value(-dropped))
                  : droppedLabel(value(dropped)),
              style: dropped < 0
                  ? strong
                  : strong.copyWith(color: theme.colors.destructive),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final RefractionFunnelStep step;
  final String value;
  final String share;
  final double barPercent;

  const _Bar({
    required this.step,
    required this.value,
    required this.share,
    required this.barPercent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final radius = BorderRadius.circular(theme.radiusLg);
    final quiet = theme.textStyle.copyWith(color: colors.mutedForeground);
    final strong = theme.textStyle.copyWith(
      color: colors.foreground,
      fontWeight: FontWeight.w700,
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: colors.background, borderRadius: radius),
      // In front, so that the fill does not paint over the outline.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: colors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: barPercent / 100,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.accent,
                    border: BorderDirectional(
                      end: BorderSide(color: colors.primary, width: 2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              spacing: 12,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.chevron_right,
                    size: 15,
                    color: colors.primary,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.label, style: strong.copyWith(fontSize: 13)),
                      if (step.description case final description?)
                        Text(description, style: quiet.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        value,
                        textAlign: TextAlign.end,
                        style: strong.copyWith(
                          fontSize: 15,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        share,
                        textAlign: TextAlign.end,
                        style: quiet.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
