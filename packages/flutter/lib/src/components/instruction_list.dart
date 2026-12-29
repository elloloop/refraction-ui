import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/semantics.dart';

import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'markup_text.dart';

/// From the start of the list to the start of a step.
const _indent = 20.0;

/// The same from ten steps on, with room for two digits.
const _wideIndent = 28.0;

/// The look of a [RefractionInstructionList], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionInstructionListStyle
    extends RefractionComponentStyle<RefractionInstructionListStyle> {
  /// The fill.
  final Color? background;

  /// The title and the steps.
  final Color? foreground;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The room inside.
  final EdgeInsetsGeometry? padding;

  /// The room between two steps.
  final double? gap;

  /// The steps, on top of the theme's body text. Their color is [foreground].
  final TextStyle? textStyle;

  /// The title, on top of [textStyle]. Its color is [foreground].
  final TextStyle? titleStyle;

  /// The number of a step.
  final Color? markerColor;

  /// The numbers, on top of [textStyle]. Their color is [markerColor].
  final TextStyle? markerStyle;

  /// Creates a style. Everything is optional.
  const RefractionInstructionListStyle({
    this.background,
    this.foreground,
    this.borderRadius,
    this.padding,
    this.gap,
    this.textStyle,
    this.titleStyle,
    this.markerColor,
    this.markerStyle,
  });

  @override
  RefractionInstructionListStyle merge(RefractionInstructionListStyle? other) {
    if (other == null) return this;
    return RefractionInstructionListStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      markerColor: markerColor ?? other.markerColor,
      markerStyle: other.markerStyle?.merge(markerStyle) ?? markerStyle,
    );
  }
}

/// Numbered steps on a quiet surface, such as how to allow the microphone in
/// the system's settings.
///
/// ```dart
/// RefractionInstructionList(
///   title: 'On your Mac',
///   steps: [
///     'Open **System Settings**.',
///     'Choose **Privacy & Security**, then **Microphone**.',
///   ],
/// )
/// ```
///
/// See also:
///
///  * [RefractionMarkupText], which draws each step.
///  * [RefractionNumberedSteps], the large steps of a landing page.
class RefractionInstructionList extends StatelessWidget {
  /// Words above the steps. They also name the list for a screen reader.
  final String? title;

  /// The steps in order, each with the marks of a [RefractionMarkupText]. Blank
  /// ones are left out.
  final List<String> steps;

  /// The widget for each `{token}` in the steps.
  final Map<String, Widget> inline;

  /// The look of this one list, before the theme's own instruction list style.
  final RefractionInstructionListStyle? style;

  /// Creates a list of steps.
  const RefractionInstructionList({
    super.key,
    required this.steps,
    this.title,
    this.inline = const {},
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      for (final step in this.steps)
        if (step.trim().isNotEmpty) step,
    ];
    if (steps.isEmpty) return const SizedBox.shrink();

    final data = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, this.style);
    final title = this.title?.trim() ?? '';
    final foreground = style?.foreground ?? data.colors.foreground;
    final gap = style?.gap ?? data.spacingSm;
    final text = data.resolvedTypography.body
        // As much room above the first line as below the last one.
        .copyWith(leadingDistribution: TextLeadingDistribution.even)
        .merge(style?.textStyle)
        .copyWith(color: foreground);
    final marker = text
        .copyWith(
          fontWeight: data.resolvedTypography.label.fontWeight,
          // The points of a list stand in one line, "1." above "4.".
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(style?.markerStyle)
        .copyWith(color: style?.markerColor ?? data.colors.mutedForeground);
    // All steps begin at one line, as far in as the room for the numbers, which
    // is wider from ten steps on and grows with the text of the device.
    final indent = MediaQuery.textScalerOf(
      context,
    ).scale(steps.length < 10 ? _indent : _wideIndent);
    return Container(
      width: double.infinity,
      padding:
          style?.padding ??
          EdgeInsets.symmetric(horizontal: data.spacingLg, vertical: 14),
      decoration: BoxDecoration(
        color: style?.background ?? data.colors.muted,
        borderRadius:
            style?.borderRadius ?? BorderRadius.circular(data.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: data.spacingSm,
        children: [
          if (title.isNotEmpty)
            Text(
              title,
              style: text
                  .copyWith(fontWeight: FontWeight.w600)
                  .merge(style?.titleStyle)
                  .copyWith(color: foreground),
            ),
          Semantics(
            role: SemanticsRole.list,
            label: title.isEmpty ? null : title,
            container: true,
            explicitChildNodes: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                for (final (index, step) in steps.indexed)
                  Semantics(
                    role: SemanticsRole.listItem,
                    container: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: data.spacingSm,
                      children: [
                        // The list itself says where in it a step is.
                        ExcludeSemantics(
                          child: SizedBox(
                            width: math.max(0, indent - data.spacingSm),
                            // A number wider than its room reaches into the
                            // padding, and the step stays where it is.
                            child: OverflowBox(
                              alignment: AlignmentDirectional.topEnd,
                              maxWidth: double.infinity,
                              fit: OverflowBoxFit.deferToChild,
                              child: Text(
                                '${index + 1}.',
                                softWrap: false,
                                style: marker,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: RefractionMarkupText(
                            step,
                            inline: inline,
                            style: text,
                          ),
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
