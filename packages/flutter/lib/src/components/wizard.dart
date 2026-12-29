import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;

import '../internal/beside_or_below.dart';
import '../internal/fill_or_scroll.dart';
import '../internal/room_for_ring.dart';
import '../internal/first_line.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'steps.dart';
import '../internal/line_icons.dart';

/// Orientation of the wizard step rail.
enum RefractionWizardOrientation {
  /// Steps are stacked vertically on the left.
  vertical,

  /// Steps are laid out horizontally across the top.
  horizontal,
}

/// The status of a step relative to the current active index.
enum RefractionWizardStepStatus {
  /// The step is already completed.
  complete,

  /// The step is currently active.
  current,

  /// The step is upcoming.
  upcoming,
}

/// A step configuration in the wizard flow.
class RefractionWizardStep {
  /// Unique identifier for the step.
  final String id;

  /// Label shown in the step rail.
  final String label;

  /// When true, the step is optional and a Skip button is shown.
  final bool optional;

  /// Creates a [RefractionWizardStep].
  const RefractionWizardStep({
    required this.id,
    required this.label,
    this.optional = false,
  });
}

/// A step state holding status and index.
class RefractionWizardStepState {
  /// The step.
  final RefractionWizardStep step;

  /// How far the step is.
  final RefractionWizardStepStatus status;

  /// The place of the step in the wizard, from 0.
  final int index;

  /// Creates the state of a step.
  const RefractionWizardStepState({
    required this.step,
    required this.status,
    required this.index,
  });
}

/// The look of a [RefractionWizard], down to the pixel. What a field leaves out
/// comes from the theme's tokens. The buttons have the look of every
/// [RefractionButton].
class RefractionWizardStyle
    extends RefractionComponentStyle<RefractionWizardStyle> {
  /// The steps, on top of the theme's own [RefractionStepsStyle].
  final RefractionStepsStyle? steps;

  /// The words "(Optional)".
  final Color? optionalColor;

  /// The words "(Optional)", on top of the theme's caption. Their color is
  /// [optionalColor].
  final TextStyle? optionalStyle;

  /// The least room between two indicators, one below the other. Defaults to
  /// 36. A long label takes more.
  final double? stepGap;

  /// The least width of a step beside others. With less room the steps scroll.
  /// Defaults to 88.
  final double? stepMinWidth;

  /// The most room that the steps take beside the content.
  final double? railWidth;

  /// The least room that the content has beside the steps. With less it goes
  /// below them.
  final double? contentMinWidth;

  /// The room between the steps and the content.
  final double? gap;

  /// The room above the buttons.
  final double? footerMargin;

  /// The room between two buttons.
  final double? footerGap;

  /// Creates a style. Everything is optional.
  const RefractionWizardStyle({
    this.steps,
    this.optionalColor,
    this.optionalStyle,
    this.stepGap,
    this.stepMinWidth,
    this.railWidth,
    this.contentMinWidth,
    this.gap,
    this.footerMargin,
    this.footerGap,
  });

  @override
  RefractionWizardStyle merge(RefractionWizardStyle? other) {
    if (other == null) return this;
    return RefractionWizardStyle(
      steps: steps?.merge(other.steps) ?? other.steps,
      optionalColor: optionalColor ?? other.optionalColor,
      optionalStyle: other.optionalStyle?.merge(optionalStyle) ?? optionalStyle,
      stepGap: stepGap ?? other.stepGap,
      stepMinWidth: stepMinWidth ?? other.stepMinWidth,
      railWidth: railWidth ?? other.railWidth,
      contentMinWidth: contentMinWidth ?? other.contentMinWidth,
      gap: gap ?? other.gap,
      footerMargin: footerMargin ?? other.footerMargin,
      footerGap: footerGap ?? other.footerGap,
    );
  }
}

/// Where a [RefractionWizard] is, for the content it shows.
///
/// ```dart
/// Builder(
///   builder: (context) {
///     final wizard = RefractionWizardScope.of(context);
///     return Text('${wizard.currentIndex + 1} of ${wizard.steps.length}');
///   },
/// )
/// ```
class RefractionWizardScope extends InheritedWidget {
  /// The step that is shown, from 0.
  final int currentIndex;

  /// The steps of the wizard.
  final List<RefractionWizardStep> steps;

  /// How the rail runs.
  final RefractionWizardOrientation orientation;

  /// Creates a [RefractionWizardScope]. A [RefractionWizard] does so itself.
  const RefractionWizardScope({
    super.key,
    required this.currentIndex,
    required this.steps,
    required this.orientation,
    required super.child,
  });

  /// The wizard around [context], which has to be in one.
  static RefractionWizardScope of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<RefractionWizardScope>();
    assert(scope != null, 'There is no RefractionWizard around this context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(RefractionWizardScope oldWidget) =>
      currentIndex != oldWidget.currentIndex ||
      steps != oldWidget.steps ||
      orientation != oldWidget.orientation;
}

/// A multi-step flow orchestration component.
///
/// Mirrors the React/Astro `Wizard` component. Supports controlled (`step`)
/// and uncontrolled (`defaultStep`) progress, custom labels, and vertical or
/// horizontal layout orientations. Where the steps and the content do not fit
/// beside each other, the content goes below the steps, and steps above the
/// content scroll where they have too little room.
///
/// While [isLoading], for as long as the answers are sent, the wizard stays on
/// its step. With [openFinishedSteps] a press on a finished step opens it again.
///
/// ```dart
/// RefractionWizard(
///   steps: const [
///     RefractionWizardStep(id: '1', label: 'Step 1'),
///     RefractionWizardStep(id: '2', label: 'Step 2', optional: true),
///     RefractionWizardStep(id: '3', label: 'Step 3'),
///   ],
///   builder: (context, index) {
///     return Text('Active step: $index');
///   },
///   onComplete: () => print('Done!'),
/// )
/// ```
class RefractionWizard extends StatefulWidget {
  /// Step configurations.
  final List<RefractionWizardStep> steps;

  /// Controlled active step index (0-based).
  final int? step;

  /// Initial step index for uncontrolled usage. Defaults to 0.
  final int defaultStep;

  /// Called when the current step changes (Next/Back/Skip).
  final ValueChanged<int>? onStepChange;

  /// Called when the user completes the final step.
  final VoidCallback? onComplete;

  /// Orientation of the step rail. Defaults to [RefractionWizardOrientation.vertical].
  final RefractionWizardOrientation orientation;

  /// Content for the active step, built dynamically.
  final Widget Function(BuildContext context, int currentIndex)? builder;

  /// Static child widget to show alongside the rail, if [builder] is not provided.
  final Widget? child;

  /// Text or widget for the Next button. Defaults to const Text('Next').
  final Widget nextLabel;

  /// Text or widget for the Back button. Defaults to const Text('Back').
  final Widget backLabel;

  /// Text or widget for the final step's action button. Defaults to const Text('Complete').
  final Widget completeLabel;

  /// Text or widget for the Skip button. Defaults to const Text('Skip').
  final Widget skipLabel;

  /// What an optional step says below its label.
  final Widget optionalLabel;

  /// What a screen reader calls the list of steps.
  final String progressLabel;

  /// Whether work is under way, such as sending the answers: the main button
  /// shows a spinner, and the wizard stays on its step.
  final bool isLoading;

  /// The words beside that spinner, such as "Sending…".
  final String? loadingLabel;

  /// Whether a press on a finished step goes back to it, with the same
  /// [onStepChange] as the Back button.
  final bool openFinishedSteps;

  /// What a screen reader calls the wizard.
  final String? semanticLabel;

  /// The look of this one wizard, before the theme's own wizard style.
  final RefractionWizardStyle? style;

  /// Creates a [RefractionWizard].
  const RefractionWizard({
    super.key,
    required this.steps,
    this.step,
    this.defaultStep = 0,
    this.onStepChange,
    this.onComplete,
    this.orientation = RefractionWizardOrientation.vertical,
    this.builder,
    this.child,
    this.nextLabel = const Text('Next'),
    this.backLabel = const Text('Back'),
    this.completeLabel = const Text('Complete'),
    this.skipLabel = const Text('Skip'),
    this.optionalLabel = const Text('(Optional)'),
    this.progressLabel = 'Progress',
    this.isLoading = false,
    this.loadingLabel,
    this.openFinishedSteps = false,
    this.semanticLabel,
    this.style,
  });

  @override
  State<RefractionWizard> createState() => _RefractionWizardState();
}

class _RefractionWizardState extends State<RefractionWizard> {
  int? _internalStep;

  bool get _isControlled => widget.step != null;

  /// Never past the last step, also while [RefractionWizard.steps] gets shorter.
  int get _currentIndex => widget.steps.isEmpty
      ? 0
      : (widget.step ?? _internalStep ?? widget.defaultStep).clamp(
          0,
          widget.steps.length - 1,
        );

  @override
  void initState() {
    super.initState();
    if (!_isControlled) {
      _internalStep = widget.defaultStep;
    }
  }

  void _goToStep(int targetIndex) {
    final clamped = targetIndex.clamp(0, widget.steps.length - 1);
    if (clamped == _currentIndex) return;
    if (!_isControlled) {
      setState(() {
        _internalStep = clamped;
      });
    }
    widget.onStepChange?.call(clamped);
  }

  void _advance() {
    if (_currentIndex >= widget.steps.length - 1) {
      widget.onComplete?.call();
      return;
    }
    _goToStep(_currentIndex + 1);
  }

  void _back() {
    if (_currentIndex <= 0) return;
    _goToStep(_currentIndex - 1);
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final isVertical =
        widget.orientation == RefractionWizardOrientation.vertical;
    final isLastStep = _currentIndex == widget.steps.length - 1;
    final isOptional =
        widget.steps.isNotEmpty && widget.steps[_currentIndex].optional;

    final railStyle = _railStyle(context, style?.steps);
    // Vertical, the steps are evenly apart, whatever is below their labels.
    final indicatorSize =
        railStyle.indicatorSize ??
        data.componentStyle<RefractionStepsStyle>()?.indicatorSize ??
        32;
    final textHeight = isVertical
        ? indicatorSize +
              (style?.stepGap ?? 36) -
              railStyle.stepGap! -
              firstLineInsets(
                context,
                markSize: indicatorSize,
                style: data.resolvedTypography.body.merge(railStyle.titleStyle),
              ).text
        : 0.0;

    Widget rail = RefractionSteps(
      orientation: isVertical ? Axis.vertical : Axis.horizontal,
      currentStep: _currentIndex,
      onStepTap: widget.openFinishedSteps ? _goToStep : null,
      headingLevel: null,
      style: railStyle,
      steps: [
        for (final (index, step) in widget.steps.indexed)
          RefractionStepItem(
            title: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: index < widget.steps.length - 1
                    ? math.max(0, textHeight)
                    : 0,
              ),
              child: _label(context, index, step, style),
            ),
            indicator: index < _currentIndex
                ? const RefractionIcon(RefractionIcons.stepCheck)
                : null,
            // The current one keeps its button, and with it the focus of whoever
            // just opened it.
            enabled: !widget.isLoading && index <= _currentIndex,
          ),
      ],
    );
    if (!isVertical) {
      rail = SizedBox(
        width: double.infinity,
        child: ClipRect(
          clipper: const RoomForRing(),
          child: FillOrScroll(
            child: LimitedBox(
              maxWidth: (style?.stepMinWidth ?? 88) * widget.steps.length,
              child: rail,
            ),
          ),
        ),
      );
    }
    rail = Semantics(
      container: true,
      explicitChildNodes: true,
      // A landmark has a name.
      role: widget.progressLabel.isEmpty ? null : SemanticsRole.navigation,
      label: widget.progressLabel,
      child: rail,
    );

    // Read in the order they are shown, also from right to left.
    final buttons = Semantics(
      container: true,
      explicitChildNodes: true,
      textDirection: Directionality.of(context),
      child: Wrap(
        spacing: style?.footerGap ?? data.spacingSm,
        runSpacing: style?.footerGap ?? data.spacingSm,
        children: [
          RefractionButton(
            onPressed: _currentIndex > 0 && !widget.isLoading ? _back : null,
            variant: RefractionButtonVariant.outline,
            child: widget.backLabel,
          ),
          if (isOptional)
            RefractionButton(
              onPressed: widget.isLoading ? null : _advance,
              variant: RefractionButtonVariant.outline,
              child: widget.skipLabel,
            ),
          RefractionButton(
            onPressed: _advance,
            isLoading: widget.isLoading,
            loadingLabel: widget.loadingLabel,
            child: isLastStep ? widget.completeLabel : widget.nextLabel,
          ),
        ],
      ),
    );
    // Children of the column itself, so that the content may be an [Expanded].
    final content = [
      RefractionWizardScope(
        currentIndex: _currentIndex,
        steps: widget.steps,
        orientation: widget.orientation,
        child: Builder(
          builder: (context) =>
              widget.builder?.call(context, _currentIndex) ??
              widget.child ??
              const SizedBox.shrink(),
        ),
      ),
      Padding(
        padding: EdgeInsets.only(top: style?.footerMargin ?? data.spacingXl),
        child: buttons,
      ),
    ];

    final gap = style?.gap ?? data.spacingLg * 2;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: isVertical
          ? BesideOrBelow(
              railMaxWidth: style?.railWidth ?? 256,
              contentMinWidth: style?.contentMinWidth ?? 288,
              gap: gap,
              rail: rail,
              // Beside the steps it is as high as they are at least, with
              // the buttons at the bottom.
              content: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: content,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                rail,
                SizedBox(height: gap),
                ...content,
              ],
            ),
    );
  }

  /// The label of a step with, below it, that the step is optional.
  Widget _label(
    BuildContext context,
    int index,
    RefractionWizardStep step,
    RefractionWizardStyle? style,
  ) {
    final data = RefractionTheme.of(context).data;
    final isVertical =
        widget.orientation == RefractionWizardOrientation.vertical;
    return _InView(
      shown: !isVertical && index == _currentIndex,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: isVertical
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        spacing: 2,
        children: [
          Text(step.label),
          if (step.optional)
            DefaultTextStyle.merge(
              style: data.resolvedTypography.caption
                  .merge(style?.optionalStyle)
                  .copyWith(
                    color: style?.optionalColor ?? data.colors.mutedForeground,
                  ),
              child: widget.optionalLabel,
            ),
        ],
      ),
    );
  }

  /// A label's line: 20 pixels for letters of 14.
  static const double _labelLineHeight = 20 / 14;

  /// The labels are lighter than the titles of other steps, unless the theme
  /// or [own] says more.
  RefractionStepsStyle _railStyle(
    BuildContext context,
    RefractionStepsStyle? own,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionStepsStyle>();
    final label = TextStyle(
      fontWeight: RefractionTheme.of(
        context,
      ).data.resolvedTypography.label.fontWeight,
      height: _labelLineHeight,
    ).merge(themed?.titleStyle).merge(own?.titleStyle);
    // Pressing the current step does nothing, so its indicator stays as it is
    // under the pointer.
    const state = RefractionStepState.current;
    final current = own?.states[state];
    final hover =
        current?.hoverIndicatorBackground ??
        own?.hoverIndicatorBackground ??
        themed?.of(state).hoverIndicatorBackground ??
        current?.indicatorBackground ??
        own?.indicatorBackground ??
        themed?.of(state).indicatorBackground ??
        Colors.transparent;
    return RefractionStepsStyle(
      titleStyle: label,
      stepGap: own?.stepGap ?? themed?.stepGap ?? 16,
      states: {
        ...?own?.states,
        state: RefractionStepsStyle(
          hoverIndicatorBackground: hover,
        ).merge(current),
      },
    ).merge(own);
  }
}

/// Brings its [child] to the middle of steps that scroll, once it is [shown].
class _InView extends StatefulWidget {
  final bool shown;
  final Widget child;

  const _InView({required this.shown, required this.child});

  @override
  State<_InView> createState() => _InViewState();
}

class _InViewState extends State<_InView> {
  @override
  void initState() {
    super.initState();
    if (widget.shown) _show();
  }

  @override
  void didUpdateWidget(_InView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shown && !oldWidget.shown) _show();
  }

  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    // Those of the steps only: the page around them stays where it is.
    final steps = Scrollable.maybeOf(context, axis: Axis.horizontal);
    final box = context.findRenderObject();
    if (steps == null || box == null) return;
    steps.position.ensureVisible(
      box,
      alignment: 0.5,
      duration: motionOf(context),
      curve: RefractionTheme.of(context).data.motionCurve,
    );
  });

  @override
  Widget build(BuildContext context) => widget.child;
}
