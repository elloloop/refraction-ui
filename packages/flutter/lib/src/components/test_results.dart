import 'package:flutter/material.dart';
import '../internal/code_text.dart';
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

  /// How long the test took to run, in milliseconds.
  final int? durationMs;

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

  /// The words of the summary and its tint when every test passed, and the
  /// expected value.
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

  /// Durations and messages.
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

/// Displays a list of test case results with pass/fail/skip status.
class RefractionTestResults extends StatelessWidget {
  /// Array of test case results to display.
  final List<TestResultData> results;

  /// When true, renders a summary bar showing "{passed}/{total} passed".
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
  Widget build(BuildContext context) {
    if (results.isEmpty) return const SizedBox.shrink();
    final theme = context.refractionTheme;
    final themed = theme.componentStyle<RefractionTestResultsStyle>();
    final look = style?.merge(themed) ?? themed;
    final colors = theme.colors;
    final border = BorderSide(
      color: look?.borderColor ?? colors.border,
      width: theme.borderWidth,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, result) in results.indexed)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: index == 0 ? null : Border(top: border),
                  ),
                  child: _row(theme, look, result),
                ),
            ],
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

    final (background, border, text) = failed > 0
        ? _tint(look?.failureColor, colors.destructive, colors.destructiveText)
        : skipped > 0
        ? (
            colors.muted,
            colors.border,
            look?.skippedColor ?? colors.mutedForeground,
          )
        : _tint(look?.successColor, colors.success, colors.successText);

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
          border: Border.all(color: border, width: theme.borderWidth),
          borderRadius: _radius(theme, look),
        ),
        child: Text(
          [
            '${count(TestStatus.pass)}/${results.length} passed',
            if (failed > 0) '$failed failed',
            if (skipped > 0) '$skipped skipped',
          ].join(' · '),
          style: theme.resolvedTypography.body
              .copyWith(fontWeight: FontWeight.w500)
              .merge(look?.summaryStyle)
              .copyWith(color: text),
        ),
      ),
    );
  }

  /// Fill, outline and words of an outcome: [own] for all, or the tokens.
  (Color, Color, Color) _tint(Color? own, Color fill, Color text) => (
    (own ?? fill).withValues(alpha: 0.08),
    (own ?? fill).withValues(alpha: 0.3),
    own ?? text,
  );

  Widget _row(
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
            child: _badge(theme, result.status),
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
                        '$duration ms',
                        style: detail.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                if (expected != null || actual != null) ...[
                  SizedBox(height: theme.spacingSm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(theme.radiusSm),
                    child: Table(
                      columnWidths: const {0: IntrinsicColumnWidth()},
                      children: [
                        if (expected != null)
                          _value(
                            theme,
                            look,
                            'expected',
                            expected,
                            look?.successColor ?? colors.success,
                            look?.successColor ?? colors.successText,
                          ),
                        if (actual != null)
                          _value(
                            theme,
                            look,
                            'actual',
                            actual,
                            look?.failureColor ?? colors.destructive,
                            look?.failureColor ?? colors.destructiveText,
                          ),
                      ],
                    ),
                  ),
                ],
                if (result.message case final message?
                    when message.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(message, style: detail),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(RefractionThemeData theme, TestStatus status) {
    final colors = theme.colors;
    final (label, variant, background, foreground) = switch (status) {
      // Most tests pass, so their badge is quieter than the others.
      TestStatus.pass => (
        'PASS',
        RefractionBadgeVariant.secondary,
        colors.success.withValues(alpha: 0.08),
        colors.successText,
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
          letterSpacing: 0.3,
          height: 16 / 11,
        ),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }

  /// The expected or the actual value, on its own tint.
  TableRow _value(
    RefractionThemeData theme,
    RefractionTestResultsStyle? look,
    String word,
    String value,
    Color tint,
    Color color,
  ) {
    final code = codeText(
      theme,
      theme.resolvedTypography.caption,
    ).merge(look?.codeStyle).copyWith(color: color);
    return TableRow(
      // Mixed with the page's colour, which a status colour as words is made
      // to be read on.
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          tint.withValues(alpha: 0.06),
          theme.colors.background,
        ),
      ),
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(10, theme.spacingXs, 6, 0),
          child: Text(word, style: code),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 6,
            vertical: theme.spacingXs,
          ),
          child: Text(value, style: code),
        ),
      ],
    );
  }
}
