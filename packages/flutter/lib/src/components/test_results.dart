import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/selectable_words.dart';
import '../internal/code_text.dart';
import '../internal/theme_measures.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'badge.dart';

/// The execution status of a single test case.
enum TestStatus { pass, fail, skip }

/// Data for a single test case result.
class TestResultData {
  /// Unique identifier for the test.
  final String id;

  /// Human-readable test name.
  final String name;

  /// Execution status.
  final TestStatus status;

  /// How long the test took to run, in milliseconds. It may have a fraction.
  final num? durationMs;

  /// Expected value (shown in diff when the test fails).
  final String? expected;

  /// Actual value received (shown in diff when the test fails).
  final String? actual;

  /// Optional message — error message on failure, skip reason, etc.
  final String? message;

  const TestResultData({
    required this.id,
    required this.name,
    required this.status,
    this.durationMs,
    this.expected,
    this.actual,
    this.message,
  });
}

/// The look of [RefractionTestResults]. What a field leaves out comes from the
/// theme's tokens; a text style is laid over the one they give. The badges
/// follow [RefractionBadgeStyle].
class RefractionTestResultsStyle
    extends RefractionComponentStyle<RefractionTestResultsStyle> {
  /// Behind the list. Defaults to [RefractionColors.card].
  final Color? background;

  /// The outline of the list and the lines between its rows.
  final Color? borderColor;

  /// The corners of the summary and the list.
  final BorderRadius? borderRadius;

  /// The room around the content of a row.
  final EdgeInsetsGeometry? padding;

  /// The room between the summary and the list.
  final double? spacing;

  /// The width of the outlines and the lines.
  final double? borderWidth;

  /// Behind a test that passed. Nothing by default, as for the other two.
  final Color? rowPassBackground;

  /// Behind a test that failed.
  final Color? rowFailBackground;

  /// Behind a test that was skipped.
  final Color? rowSkipBackground;

  /// The fill of the badge of a test that passed. It is quieter than the others,
  /// since most tests pass.
  final Color? badgePassBackground;

  /// The word on that badge.
  final Color? badgePassForeground;

  /// The fill of the summary when every test passed.
  final Color? summaryPassBackground;

  /// Its outline then.
  final Color? summaryPassBorderColor;

  /// Its words then.
  final Color? summaryPassForeground;

  /// The fill of the summary when a test failed.
  final Color? summaryFailBackground;

  /// Its outline then.
  final Color? summaryFailBorderColor;

  /// Its words then.
  final Color? summaryFailForeground;

  /// The fill of the summary when tests were only skipped.
  final Color? summarySkipBackground;

  /// Its outline then.
  final Color? summarySkipBorderColor;

  /// Its words then.
  final Color? summarySkipForeground;

  /// The corners of the box around the expected and the actual value.
  final BorderRadius? diffBorderRadius;

  /// Behind the expected value.
  final Color? expectedBackground;

  /// The expected value.
  final Color? expectedForeground;

  /// Behind the actual value.
  final Color? actualBackground;

  /// The actual value.
  final Color? actualForeground;

  /// The words of the summary and its tint when every test passed, and the
  /// expected value. A field for one of them comes before it, as it does for
  /// the next two.
  final Color? successColor;

  /// The words of the summary and its tint when a test failed, and the actual
  /// value.
  final Color? failureColor;

  /// The words of the summary when tests were only skipped.
  final Color? skippedColor;

  /// The summary. Its colour comes from the outcome.
  final TextStyle? summaryStyle;

  /// The name of a test.
  final TextStyle? nameStyle;

  /// Durations, messages and the words before a value.
  final TextStyle? detailStyle;

  /// The expected and the actual value. Their colours come from the outcome.
  final TextStyle? codeStyle;

  /// Creates a style. Everything is optional.
  const RefractionTestResultsStyle({
    this.background,
    this.borderColor,
    this.borderRadius,
    this.padding,
    this.spacing,
    this.borderWidth,
    this.rowPassBackground,
    this.rowFailBackground,
    this.rowSkipBackground,
    this.badgePassBackground,
    this.badgePassForeground,
    this.summaryPassBackground,
    this.summaryPassBorderColor,
    this.summaryPassForeground,
    this.summaryFailBackground,
    this.summaryFailBorderColor,
    this.summaryFailForeground,
    this.summarySkipBackground,
    this.summarySkipBorderColor,
    this.summarySkipForeground,
    this.diffBorderRadius,
    this.expectedBackground,
    this.expectedForeground,
    this.actualBackground,
    this.actualForeground,
    this.successColor,
    this.failureColor,
    this.skippedColor,
    this.summaryStyle,
    this.nameStyle,
    this.detailStyle,
    this.codeStyle,
  });

  @override
  RefractionTestResultsStyle merge(RefractionTestResultsStyle? other) {
    if (other == null) return this;
    return RefractionTestResultsStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      spacing: spacing ?? other.spacing,
      borderWidth: borderWidth ?? other.borderWidth,
      rowPassBackground: rowPassBackground ?? other.rowPassBackground,
      rowFailBackground: rowFailBackground ?? other.rowFailBackground,
      rowSkipBackground: rowSkipBackground ?? other.rowSkipBackground,
      badgePassBackground: badgePassBackground ?? other.badgePassBackground,
      badgePassForeground: badgePassForeground ?? other.badgePassForeground,
      summaryPassBackground:
          summaryPassBackground ?? other.summaryPassBackground,
      summaryPassBorderColor:
          summaryPassBorderColor ?? other.summaryPassBorderColor,
      summaryPassForeground:
          summaryPassForeground ?? other.summaryPassForeground,
      summaryFailBackground:
          summaryFailBackground ?? other.summaryFailBackground,
      summaryFailBorderColor:
          summaryFailBorderColor ?? other.summaryFailBorderColor,
      summaryFailForeground:
          summaryFailForeground ?? other.summaryFailForeground,
      summarySkipBackground:
          summarySkipBackground ?? other.summarySkipBackground,
      summarySkipBorderColor:
          summarySkipBorderColor ?? other.summarySkipBorderColor,
      summarySkipForeground:
          summarySkipForeground ?? other.summarySkipForeground,
      diffBorderRadius: diffBorderRadius ?? other.diffBorderRadius,
      expectedBackground: expectedBackground ?? other.expectedBackground,
      expectedForeground: expectedForeground ?? other.expectedForeground,
      actualBackground: actualBackground ?? other.actualBackground,
      actualForeground: actualForeground ?? other.actualForeground,
      successColor: successColor ?? other.successColor,
      failureColor: failureColor ?? other.failureColor,
      skippedColor: skippedColor ?? other.skippedColor,
      summaryStyle: other.summaryStyle?.merge(summaryStyle) ?? summaryStyle,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      detailStyle: other.detailStyle?.merge(detailStyle) ?? detailStyle,
      codeStyle: other.codeStyle?.merge(codeStyle) ?? codeStyle,
    );
  }
}

/// Displays a list of test case results with pass/fail/skip status, how long
/// each took, and what a failed one expected and got.
///
/// ```dart
/// RefractionTestResults(
///   results: [
///     TestResultData(
///       id: 'divides',
///       name: 'divides by zero',
///       status: TestStatus.fail,
///       expected: 'Infinity',
///       actual: '0',
///     ),
///   ],
/// )
/// ```
class RefractionTestResults extends StatelessWidget {
  /// Array of test case results to display.
  final List<TestResultData> results;

  /// Whether a bar above the list says how many passed, failed and were
  /// skipped. It is in the colour of the outcome.
  final bool showSummary;

  /// The look of these results. What it leaves out comes from the
  /// [RefractionTestResultsStyle] of the theme, and then from its tokens.
  final RefractionTestResultsStyle? style;

  /// Creates a [RefractionTestResults].
  const RefractionTestResults({
    super.key,
    required this.results,
    this.showSummary = true,
    this.style,
  });

  /// Room for the widest badge, so that the names line up.
  static const double _badgeWidth = 48;

  @override
  Widget build(BuildContext context) =>
      SelectableWords(child: _results(context));

  Widget _results(BuildContext context) {
    if (results.isEmpty) return const SizedBox.shrink();
    final theme = context.refractionTheme;
    final themed = theme.componentStyle<RefractionTestResultsStyle>();
    final look = style?.merge(themed) ?? themed;
    final colors = theme.colors;
    final border = BorderSide(
      color: look?.borderColor ?? colors.border,
      width: look?.borderWidth ?? theme.lineWidth,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showSummary) ...[
          _summary(theme, look),
          SizedBox(height: look?.spacing ?? theme.spacingMd),
        ],
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: look?.background ?? colors.card,
            borderRadius: _radius(theme, look),
          ),
          foregroundDecoration: BoxDecoration(
            border: Border.fromBorderSide(border),
            borderRadius: _radius(theme, look),
          ),
          child: Semantics(
            role: SemanticsRole.list,
            container: true,
            explicitChildNodes: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, result) in results.indexed)
                  Semantics(
                    role: SemanticsRole.listItem,
                    container: true,
                    // A Container, so that the line takes its own room.
                    child: Container(
                      decoration: BoxDecoration(
                        color: switch (result.status) {
                          TestStatus.pass => look?.rowPassBackground,
                          TestStatus.fail => look?.rowFailBackground,
                          TestStatus.skip => look?.rowSkipBackground,
                        },
                        border: index == 0 ? null : Border(top: border),
                      ),
                      child: _row(context, theme, look, result),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  BorderRadius _radius(
    RefractionThemeData theme,
    RefractionTestResultsStyle? look,
  ) => look?.borderRadius ?? BorderRadius.circular(theme.radiusLg);

  Widget _summary(RefractionThemeData theme, RefractionTestResultsStyle? look) {
    final colors = theme.colors;
    int count(TestStatus status) =>
        results.where((result) => result.status == status).length;
    final failed = count(TestStatus.fail);
    final skipped = count(TestStatus.skip);

    final Color background, border, text;
    if (failed > 0) {
      final color = look?.failureColor ?? colors.destructiveText;
      background = look?.summaryFailBackground ?? color.withValues(alpha: 0.08);
      border = look?.summaryFailBorderColor ?? color.withValues(alpha: 0.3);
      text = look?.summaryFailForeground ?? color;
    } else if (skipped > 0) {
      background = look?.summarySkipBackground ?? colors.muted;
      border = look?.summarySkipBorderColor ?? colors.border;
      text =
          look?.summarySkipForeground ??
          look?.skippedColor ??
          colors.mutedForeground;
    } else {
      final color = look?.successColor ?? colors.success;
      background = look?.summaryPassBackground ?? color.withValues(alpha: 0.08);
      border = look?.summaryPassBorderColor ?? color.withValues(alpha: 0.3);
      text =
          look?.summaryPassForeground ??
          look?.successColor ??
          colors.successText;
    }

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacingMd,
          vertical: theme.spacingSm,
        ),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(
            color: border,
            width: look?.borderWidth ?? theme.lineWidth,
          ),
          borderRadius: _radius(theme, look),
        ),
        child: Text(
          [
            '${count(TestStatus.pass)}/${results.length} passed',
            if (failed > 0) '$failed failed',
            if (skipped > 0) '$skipped skipped',
          ].join(' · '),
          style: theme.resolvedTypography.body
              .copyWith(
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              )
              .merge(look?.summaryStyle)
              .copyWith(color: text),
        ),
      ),
    );
  }

  /// The room of the word before a value: eight characters of code and the
  /// space around them, so that all values start on one line.
  double _wordWidth(
    BuildContext context,
    RefractionThemeData theme,
    RefractionTestResultsStyle? look,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: '0' * 8,
        style: codeText(
          theme,
          theme.resolvedTypography.caption,
        ).merge(look?.codeStyle),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return 10 + width + 12;
  }

  Widget _row(
    BuildContext context,
    RefractionThemeData theme,
    RefractionTestResultsStyle? look,
    TestResultData result,
  ) {
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final detail = type.caption
        .copyWith(color: colors.mutedForeground)
        .merge(look?.detailStyle);
    final failed = result.status == TestStatus.fail;
    final expected = failed ? result.expected : null;
    final actual = failed ? result.actual : null;

    return Padding(
      padding:
          look?.padding ??
          EdgeInsets.symmetric(horizontal: theme.spacingMd, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 10,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _badgeWidth),
            child: _badge(theme, look, result.status),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 10,
                  children: [
                    Expanded(
                      child: Text(
                        result.name,
                        style: type.body
                            .copyWith(
                              fontWeight: FontWeight.w500,
                              color: colors.foreground,
                            )
                            .merge(look?.nameStyle),
                      ),
                    ),
                    if (result.durationMs case final duration?)
                      Text(
                        '${_number(duration)} ms',
                        style: detail.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                if (expected != null || actual != null) ...[
                  SizedBox(height: theme.spacingSm),
                  ClipRRect(
                    borderRadius:
                        look?.diffBorderRadius ??
                        BorderRadius.circular(theme.radiusSm),
                    child: Table(
                      columnWidths: {
                        0: FixedColumnWidth(_wordWidth(context, theme, look)),
                      },
                      children: [
                        if (expected != null)
                          _value(
                            theme,
                            look,
                            'expected',
                            expected,
                            look?.expectedBackground ??
                                (look?.successColor ?? colors.success)
                                    .withValues(alpha: 0.06),
                            look?.expectedForeground ??
                                look?.successColor ??
                                colors.successText,
                          ),
                        if (actual != null)
                          _value(
                            theme,
                            look,
                            'actual',
                            actual,
                            look?.actualBackground ??
                                (look?.failureColor ?? colors.destructiveText)
                                    .withValues(alpha: 0.06),
                            look?.actualForeground ??
                                look?.failureColor ??
                                colors.destructiveText,
                          ),
                      ],
                    ),
                  ),
                ],
                if (result.message case final message?
                    when message.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  // A node of its own, so that it is read after the values
                  // above it.
                  Semantics(
                    container: true,
                    child: Text(message, style: _lines(detail)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// [number] without a fraction that says nothing.
  static String _number(num number) =>
      number.isFinite && number == number.roundToDouble()
      ? number.toStringAsFixed(0)
      : '$number';

  /// Text of several lines, with room between them.
  static TextStyle _lines(TextStyle style) => style.copyWith(height: 1.625);

  Widget _badge(
    RefractionThemeData theme,
    RefractionTestResultsStyle? look,
    TestStatus status,
  ) {
    final colors = theme.colors;
    final (label, variant, background, foreground) = switch (status) {
      // Most tests pass, so their badge is quieter than the others.
      TestStatus.pass => (
        'PASS',
        RefractionBadgeVariant.secondary,
        look?.badgePassBackground ?? colors.success.withValues(alpha: 0.08),
        look?.badgePassForeground ?? colors.successText,
      ),
      TestStatus.fail => (
        'FAIL',
        RefractionBadgeVariant.destructive,
        null,
        null,
      ),
      TestStatus.skip => ('SKIP', RefractionBadgeVariant.secondary, null, null),
    };
    return RefractionBadge(
      variant: variant,
      style: RefractionBadgeStyle(
        background: background,
        foreground: foreground,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        textStyle: theme.resolvedTypography.kicker.copyWith(
          // A status is a step heavier; a skip says nothing went either way.
          fontWeight: status == TestStatus.skip
              ? FontWeight.w500
              : FontWeight.w600,
          letterSpacing: 0.3,
          height: 16 / 11,
        ),
      ),
      // Capitals are a matter of looks; the word read is the status.
      child: Text(
        label,
        semanticsLabel: status.name,
        textAlign: TextAlign.center,
      ),
    );
  }

  /// The expected or the actual value, on its own tint.
  TableRow _value(
    RefractionThemeData theme,
    RefractionTestResultsStyle? look,
    String word,
    String value,
    Color background,
    Color foreground,
  ) {
    final caption = _lines(
      codeText(theme, theme.resolvedTypography.caption).copyWith(
        color: ColorMath.readableOn(theme.colors.mutedForeground, [
          Color.alphaBlend(background, theme.colors.card),
        ]),
      ),
    );
    return TableRow(
      decoration: BoxDecoration(color: background),
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(10, theme.spacingXs, 12, 0),
          // It is not part of the value that is copied.
          child: UnselectableWords(
            child: Text(
              word,
              style: caption
                  .merge(look?.codeStyle)
                  .copyWith(color: look?.detailStyle?.color ?? caption.color),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            0,
            theme.spacingXs,
            10,
            theme.spacingXs,
          ),
          child: Text(
            value,
            style: caption.merge(look?.codeStyle).copyWith(color: foreground),
          ),
        ),
      ],
    );
  }
}
