import 'package:flutter/material.dart';

import '../internal/first_line.dart';
import '../internal/focus_ring.dart';
import '../internal/heading_button.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The visual state of a [RefractionStepItem].
enum RefractionStepState {
  /// The step has been passed.
  completed,

  /// The step is currently active.
  current,

  /// The step has not been reached yet.
  upcoming;

  /// The word the web packages use for [current].
  static const RefractionStepState active = current;
}

/// A single step in a [RefractionSteps] sequence.
class RefractionStepItem {
  /// The main title of the step.
  final Widget title;

  /// Optional secondary text describing the step.
  final Widget? description;

  /// Optional widget in place of the number in the indicator (e.g. an icon). It
  /// takes the size and the color that go with the state of the step.
  final Widget? indicator;

  /// Where the step stands, if not where [RefractionSteps.currentStep] puts it:
  /// a step that was skipped, say, is still upcoming behind the current one.
  final RefractionStepState? status;

  /// Whether the step can be pressed, in steps with a
  /// [RefractionSteps.onStepTap]. One that cannot looks as it does without.
  final bool enabled;

  /// Creates a [RefractionStepItem].
  const RefractionStepItem({
    required this.title,
    this.description,
    this.indicator,
    this.status,
    this.enabled = true,
  });
}

/// The look of a [RefractionSteps], down to the pixel. What a field leaves out
/// comes from the theme's tokens.
class RefractionStepsStyle
    extends RefractionComponentStyle<RefractionStepsStyle> {
  /// The width and height of an indicator.
  final double? indicatorSize;

  /// The corners of an indicator. Without them it is a circle.
  final BorderRadius? indicatorRadius;

  /// The outline's width of an indicator.
  final double? indicatorBorderWidth;

  /// The fill of an indicator.
  final Color? indicatorBackground;

  /// The fill of an indicator under the pointer, where a step can be tapped.
  final Color? hoverIndicatorBackground;

  /// The number or the icon in an indicator.
  final Color? indicatorForeground;

  /// The outline of an indicator.
  final Color? indicatorBorderColor;

  /// The number in an indicator, on top of the theme's body text. Its color is
  /// [indicatorForeground].
  final TextStyle? indicatorTextStyle;

  /// The ring around the indicator of the step that has the keyboard's focus.
  final Color? focusRingColor;

  /// The line from a step to the next one.
  final Color? connectorColor;

  /// How thick that line is. `0` draws none.
  final double? connectorWidth;

  /// The room between the line and an indicator.
  final double? connectorGap;

  /// The title of a step.
  final Color? titleColor;

  /// The titles, on top of the theme's body text. Their color is [titleColor].
  final TextStyle? titleStyle;

  /// The description of a step.
  final Color? descriptionColor;

  /// The descriptions, on top of the theme's body text. Their color is
  /// [descriptionColor].
  final TextStyle? descriptionStyle;

  /// The room between an indicator and its text. Defaults to 12.
  final double? indicatorGap;

  /// The room between two steps, one below the other.
  final double? stepGap;

  /// Corrections for the steps in one state.
  final Map<RefractionStepState, RefractionStepsStyle> states;

  /// Creates a style. Everything is optional.
  const RefractionStepsStyle({
    this.indicatorSize,
    this.indicatorRadius,
    this.indicatorBorderWidth,
    this.indicatorBackground,
    this.hoverIndicatorBackground,
    this.indicatorForeground,
    this.indicatorBorderColor,
    this.indicatorTextStyle,
    this.focusRingColor,
    this.connectorColor,
    this.connectorWidth,
    this.connectorGap,
    this.titleColor,
    this.titleStyle,
    this.descriptionColor,
    this.descriptionStyle,
    double? indicatorGap,
    @Deprecated('Use indicatorGap') double? gap,
    this.stepGap,
    this.states = const {},
  }) : indicatorGap = indicatorGap ?? gap;

  /// The old name of [indicatorGap].
  @Deprecated('Use indicatorGap')
  double? get gap => indicatorGap;

  @override
  RefractionStepsStyle merge(RefractionStepsStyle? other) {
    if (other == null) return this;
    return RefractionStepsStyle(
      indicatorSize: indicatorSize ?? other.indicatorSize,
      indicatorRadius: indicatorRadius ?? other.indicatorRadius,
      indicatorBorderWidth: indicatorBorderWidth ?? other.indicatorBorderWidth,
      indicatorBackground: indicatorBackground ?? other.indicatorBackground,
      hoverIndicatorBackground:
          hoverIndicatorBackground ?? other.hoverIndicatorBackground,
      indicatorForeground: indicatorForeground ?? other.indicatorForeground,
      indicatorBorderColor: indicatorBorderColor ?? other.indicatorBorderColor,
      indicatorTextStyle:
          other.indicatorTextStyle?.merge(indicatorTextStyle) ??
          indicatorTextStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      connectorColor: connectorColor ?? other.connectorColor,
      connectorWidth: connectorWidth ?? other.connectorWidth,
      connectorGap: connectorGap ?? other.connectorGap,
      titleColor: titleColor ?? other.titleColor,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionColor: descriptionColor ?? other.descriptionColor,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      indicatorGap: indicatorGap ?? other.indicatorGap,
      stepGap: stepGap ?? other.stepGap,
      states: states.isEmpty ? other.states : states,
    );
  }

  /// The style of a step in [state]: the corrections for that state, then the
  /// fields that hold for every step.
  RefractionStepsStyle of(RefractionStepState state) =>
      states[state]?.merge(this) ?? this;

  /// The style of a step in [context], with [own] before the theme's.
  static RefractionStepsStyle? resolve(
    BuildContext context,
    RefractionStepsStyle? own,
    RefractionStepState state,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionStepsStyle>()?.of(state);
    return own?.of(state).merge(themed) ?? themed;
  }
}

/// A component that guides users through a sequence of steps.
///
/// Mirrors the shadcn-ui `Steps` primitive shipped in the React
/// and Astro Refraction UI packages.
///
/// ```dart
/// RefractionSteps(
///   currentStep: 1,
///   onStepTap: (index) => print('Tapped step $index'),
///   steps: const [
///     RefractionStepItem(
///       title: Text('Account Details'),
///       description: Text('Setup your login'),
///     ),
///     RefractionStepItem(
///       title: Text('Payment'),
///       description: Text('Add a credit card'),
///     ),
///   ],
/// )
/// ```
class RefractionSteps extends StatelessWidget {
  /// The ordered sequence of steps.
  final List<RefractionStepItem> steps;

  /// The index of the currently active step. Steps before this index are
  /// considered [RefractionStepState.completed], and steps after are
  /// [RefractionStepState.upcoming].
  final int currentStep;

  /// Called when a step is tapped. If null, the steps are not interactive, and
  /// with it still those are not whose [RefractionStepItem.enabled] is false.
  final ValueChanged<int>? onStepTap;

  /// A builder for custom connectors between steps.
  ///
  /// The [state] provided is the state of the step immediately *preceding*
  /// the connector. So if the user is on step 1 (0-indexed), the connector
  /// between step 0 and 1 will have state [RefractionStepState.completed].
  final Widget Function(
    BuildContext context,
    int index,
    RefractionStepState state,
  )?
  connectorBuilder;

  /// The level the titles have as headings, from 1 to 6. Take the one that fits
  /// what is around the steps, or null for titles that are no headings.
  final int? headingLevel;

  /// Whether the steps are laid out vertically or horizontally. Side by side
  /// they share the width evenly, each with its text below its indicator.
  final Axis orientation;

  /// The look of these steps, before the theme's own steps style.
  final RefractionStepsStyle? style;

  /// Creates a [RefractionSteps] component.
  const RefractionSteps({
    super.key,
    required this.steps,
    this.currentStep = 0,
    this.onStepTap,
    this.connectorBuilder,
    this.orientation = Axis.vertical,
    this.headingLevel = 4,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'headingLevel must be from 1 to 6',
       );

  RefractionStepState _stateOf(int index) =>
      steps[index].status ??
      (index < currentStep
          ? RefractionStepState.completed
          : index == currentStep
          ? RefractionStepState.current
          : RefractionStepState.upcoming);

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();
    return orientation == Axis.vertical
        ? _buildVertical(context)
        : _buildHorizontal(context);
  }

  Widget _buildVertical(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final size = style?.indicatorSize ?? _indicatorSize;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < steps.length; index++)
          _pressable(index, (hovered, focused) {
            final isLast = index == steps.length - 1;
            final insets = firstLineInsets(
              context,
              markSize: size,
              style: _titleStyle(context, _stateOf(index)),
            );
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: style?.indicatorGap ?? data.spacingMd,
                children: [
                  Column(
                    children: [
                      SizedBox(height: insets.mark),
                      Semantics(
                        container: true,
                        child: _indicator(
                          context,
                          index,
                          size,
                          hovered,
                          focused,
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: style?.connectorGap ?? _connectorGap,
                            ),
                            child: _connector(context, index),
                          ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: insets.text,
                        bottom: isLast
                            ? 0
                            : style?.stepGap ?? data.spacingXl + data.spacingSm,
                      ),
                      child: _text(context, index),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildHorizontal(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final size = style?.indicatorSize ?? _indicatorSize;

    return Stack(
      children: [
        // The lines run from the middle of one step to the middle of the next,
        // so the row begins and ends with half a step.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: size,
          child: Row(
            children: [
              const Spacer(),
              for (var index = 0; index < steps.length - 1; index++)
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          size / 2 + (style?.connectorGap ?? _connectorGap),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: _connector(context, index),
                    ),
                  ),
                ),
              const Spacer(),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < steps.length; index++)
              Expanded(
                child: _pressable(
                  index,
                  (hovered, focused) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        container: true,
                        child: _indicator(
                          context,
                          index,
                          size,
                          hovered,
                          focused,
                        ),
                      ),
                      SizedBox(height: style?.indicatorGap ?? data.spacingMd),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: data.spacingSm,
                        ),
                        child: _text(context, index, centered: true),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  static const double _indicatorSize = 32;
  static const double _connectorGap = 6;

  /// The lines of a title and a description are 20 high at a text size of 14.
  static const double _lineHeight = 20 / 14;

  /// Whether a press on the step at [index] does anything.
  bool _pressed(int index) => onStepTap != null && steps[index].enabled;

  /// One step: a single button for the keyboard and a screen reader, where it
  /// can be tapped.
  Widget _pressable(
    int index,
    Widget Function(bool hovered, bool focused) build,
  ) {
    if (!_pressed(index)) return build(false, false);
    final selected = _stateOf(index) == RefractionStepState.current
        ? true
        : null;
    final level = headingLevel;
    final button = Pressable(
      onPressed: () => onStepTap!(index),
      // The number and the description are read by themselves.
      merges: false,
      builder: (context, hovered, focused) =>
          Semantics(selected: selected, child: build(hovered, focused)),
    );
    return level == null ? button : HeadingButton(level: level, child: button);
  }

  Widget _indicator(
    BuildContext context,
    int index,
    double size,
    bool hovered,
    bool focused,
  ) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final state = _stateOf(index);
    final style = RefractionStepsStyle.resolve(context, this.style, state);
    final (background, hoverBackground, ink, line) = switch (state) {
      RefractionStepState.completed => (
        colors.primary,
        Color.alphaBlend(
          colors.primary.withValues(alpha: 0.9),
          colors.background,
        ),
        colors.primaryForeground,
        colors.primary,
      ),
      RefractionStepState.current => (
        Colors.transparent,
        colors.muted,
        colors.primaryText,
        colors.primary,
      ),
      RefractionStepState.upcoming => (
        Colors.transparent,
        colors.muted,
        colors.mutedForeground,
        colors.input,
      ),
    };
    final foreground = style?.indicatorForeground ?? ink;
    final radius = style?.indicatorRadius;
    final shape = radius == null ? BoxShape.circle : BoxShape.rectangle;

    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: radius,
        color: hovered
            ? style?.hoverIndicatorBackground ??
                  style?.indicatorBackground ??
                  hoverBackground
            : style?.indicatorBackground ?? background,
        border: Border.all(
          color: style?.indicatorBorderColor ?? line,
          width: style?.indicatorBorderWidth ?? 2,
        ),
      ),
      foregroundDecoration: focusRing(
        shown: focused,
        color: style?.focusRingColor ?? colors.ring,
        width: data.focusRingWidth,
        shape: shape,
        borderRadius: radius,
      ),
      // A long number, or one that a person has scaled up, stays in the circle.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: IconTheme.merge(
          data: IconThemeData(size: size / 2, color: foreground),
          child: DefaultTextStyle(
            style: data.resolvedTypography.body
                .copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  leadingDistribution: TextLeadingDistribution.even,
                )
                .merge(style?.indicatorTextStyle)
                .copyWith(color: foreground),
            child: steps[index].indicator ?? Text('${index + 1}'),
          ),
        ),
      ),
    );
  }

  Widget _connector(BuildContext context, int index) {
    final state = _stateOf(index);
    if (connectorBuilder case final builder?) {
      return builder(context, index, state);
    }
    final data = RefractionTheme.of(context).data;
    final style = RefractionStepsStyle.resolve(context, this.style, state);
    final width = style?.connectorWidth ?? 2;
    return AnimatedContainer(
      duration: motionOf(context),
      curve: data.motionCurve,
      width: orientation == Axis.vertical ? width : null,
      height: orientation == Axis.horizontal ? width : null,
      decoration: BoxDecoration(
        color:
            style?.connectorColor ??
            (state == RefractionStepState.completed
                ? data.colors.primary
                : data.colors.border),
        // Its ends are round.
        borderRadius: BorderRadius.circular(width / 2),
      ),
    );
  }

  TextStyle _titleStyle(BuildContext context, RefractionStepState state) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionStepsStyle.resolve(context, this.style, state);
    return data.resolvedTypography.body
        .copyWith(fontWeight: FontWeight.w600, height: _lineHeight)
        .merge(style?.titleStyle)
        .copyWith(
          color:
              style?.titleColor ??
              (state == RefractionStepState.upcoming
                  ? data.colors.mutedForeground
                  : data.colors.foreground),
        );
  }

  /// The title of the step where nothing presses it: the heading, and the one
  /// that is current. A button and its heading are around the whole step.
  Widget _named(int index, Widget title) {
    if (_pressed(index)) return title;
    final level = headingLevel;
    return Semantics(
      container: true,
      selected: _stateOf(index) == RefractionStepState.current ? true : null,
      header: level == null ? null : true,
      headingLevel: level,
      child: title,
    );
  }

  Widget _text(BuildContext context, int index, {bool centered = false}) {
    final step = steps[index];
    final state = _stateOf(index);
    final data = RefractionTheme.of(context).data;
    final style = RefractionStepsStyle.resolve(context, this.style, state);
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _named(
          index,
          DefaultTextStyle(
            style: _titleStyle(context, state),
            textAlign: align,
            child: step.title,
          ),
        ),
        if (step.description case final description?)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            // A paragraph of its own, not part of the heading.
            child: Semantics(
              container: true,
              child: DefaultTextStyle(
                style: data.resolvedTypography.body
                    .copyWith(height: _lineHeight)
                    .merge(style?.descriptionStyle)
                    .copyWith(
                      color:
                          style?.descriptionColor ??
                          data.colors.mutedForeground,
                    ),
                textAlign: align,
                child: description,
              ),
            ),
          ),
      ],
    );
  }
}
