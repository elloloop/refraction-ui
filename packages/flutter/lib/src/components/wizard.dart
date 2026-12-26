import 'package:flutter/material.dart';
import '../internal/beside_or_below.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'steps.dart';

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
      railWidth: railWidth ?? other.railWidth,
      contentMinWidth: contentMinWidth ?? other.contentMinWidth,
      gap: gap ?? other.gap,
      footerMargin: footerMargin ?? other.footerMargin,
      footerGap: footerGap ?? other.footerGap,
    );
  }
}

/// A multi-step flow orchestration component.
///
/// Mirrors the React/Astro `Wizard` component. Supports controlled (`step`)
/// and uncontrolled (`defaultStep`) progress, custom labels, and vertical or
/// horizontal layout orientations. Where the steps and the content do not fit
/// beside each other, the content goes below the steps.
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

    final rail = RefractionSteps(
      orientation: isVertical ? Axis.vertical : Axis.horizontal,
      currentStep: _currentIndex,
      style: _railStyle(context, style?.steps),
      steps: [
        for (final (index, step) in widget.steps.indexed)
          RefractionStepItem(
            title: Text(step.label),
            description: step.optional
                ? Text(
                    '(Optional)',
                    style: data.resolvedTypography.caption
                        .merge(style?.optionalStyle)
                        .copyWith(
                          color:
                              style?.optionalColor ??
                              data.colors.mutedForeground,
                        ),
                  )
                : null,
            indicator: index < _currentIndex ? const Icon(Icons.check) : null,
          ),
      ],
    );

    // Children of the column itself, so that the content may be an [Expanded].
    final content = [
      widget.builder?.call(context, _currentIndex) ??
          widget.child ??
          const SizedBox.shrink(),
      SizedBox(height: style?.footerMargin ?? data.spacingXl),
      Wrap(
        spacing: style?.footerGap ?? data.spacingSm,
        runSpacing: style?.footerGap ?? data.spacingSm,
        children: [
          RefractionButton(
            onPressed: _currentIndex > 0 ? _back : null,
            variant: RefractionButtonVariant.outline,
            child: widget.backLabel,
          ),
          if (isOptional)
            RefractionButton(
              onPressed: _advance,
              variant: RefractionButtonVariant.outline,
              child: widget.skipLabel,
            ),
          RefractionButton(
            onPressed: _advance,
            child: isLastStep ? widget.completeLabel : widget.nextLabel,
          ),
        ],
      ),
    ];

    final gap = style?.gap ?? data.spacingLg * 2;
    if (isVertical) {
      return BesideOrBelow(
        railMaxWidth: style?.railWidth ?? 256,
        contentMinWidth: style?.contentMinWidth ?? 288,
        gap: gap,
        rail: rail,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: content,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        rail,
        SizedBox(height: gap),
        ...content,
      ],
    );
  }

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
    ).merge(themed?.titleStyle).merge(own?.titleStyle);
    return RefractionStepsStyle(titleStyle: label).merge(own);
  }
}
