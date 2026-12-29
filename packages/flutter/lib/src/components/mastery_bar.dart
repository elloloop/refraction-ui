import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../internal/corrected_style.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionMasteryBar]. What a field leaves out comes from
/// the theme's tokens; a text style is laid over the one they give.
class RefractionMasteryBarStyle
    extends RefractionComponentStyle<RefractionMasteryBarStyle> {
  /// The fill. Defaults to [RefractionColors.primary].
  final Color? color;

  /// The fill of a muted bar.
  final Color? mutedColor;

  /// The track behind the fill.
  final Color? trackColor;

  /// The height of the track in every size that [sizes] leaves out.
  final double? height;

  /// Corrections for single sizes, such as a [height] of 16 for the largest.
  /// They win over the fields beside them.
  final Map<RefractionMasteryBarSize, RefractionMasteryBarStyle> sizes;

  /// How long the fill takes to a new value. Defaults to twice
  /// [RefractionThemeData.motionDuration], and to nothing under reduced motion.
  final Duration? duration;

  /// The corners of the track and the fill.
  final BorderRadius? borderRadius;

  /// The room between the labels and the track.
  final double? spacing;

  /// The label at the start.
  final TextStyle? leadingLabelStyle;

  /// The label at the end.
  final TextStyle? labelStyle;

  /// Creates a style. Everything is optional.
  const RefractionMasteryBarStyle({
    this.color,
    this.mutedColor,
    this.trackColor,
    this.height,
    this.sizes = const {},
    this.duration,
    this.borderRadius,
    this.spacing,
    this.leadingLabelStyle,
    this.labelStyle,
  });

  @override
  RefractionMasteryBarStyle merge(RefractionMasteryBarStyle? other) {
    if (other == null) return this;
    return RefractionMasteryBarStyle(
      color: color ?? other.color,
      mutedColor: mutedColor ?? other.mutedColor,
      trackColor: trackColor ?? other.trackColor,
      height: height ?? other.height,
      sizes: {
        ...other.sizes,
        for (final MapEntry(:key, :value) in sizes.entries)
          key: value.merge(other.sizes[key]),
      },
      duration: duration ?? other.duration,
      borderRadius: borderRadius ?? other.borderRadius,
      spacing: spacing ?? other.spacing,
      leadingLabelStyle:
          other.leadingLabelStyle?.merge(leadingLabelStyle) ??
          leadingLabelStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
    );
  }

  /// The style of a bar of [size].
  RefractionMasteryBarStyle of(RefractionMasteryBarSize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// Height presets for the [RefractionMasteryBar] track.
enum RefractionMasteryBarSize {
  /// Height of 6.0.
  sm,

  /// Height of 8.0.
  md,

  /// Height of 12.0.
  lg,
}

/// RefractionMasteryBar — a labelled linear progress bar for skill/concept mastery.
///
/// Renders a progress bar with an optional header row containing a leading label (left)
/// and a trailing label (right).
///
/// Mirrors the react-mastery-bar / astro-mastery-bar equivalents.
class RefractionMasteryBar extends StatelessWidget {
  /// Progress value (0–100). Values outside this range are clamped.
  final double value;

  /// Label shown on the right side of the header row.
  final String? label;

  /// Label shown on the left side of the header row.
  final String? leadingLabel;

  /// Visual size of the track. Defaults to [RefractionMasteryBarSize.md].
  final RefractionMasteryBarSize size;

  /// Renders the fill at reduced opacity to indicate a muted/secondary state.
  final bool muted;

  /// What a screen reader calls the bar. Defaults to [leadingLabel], and
  /// without one to 'Mastery progress'.
  final String? semanticLabel;

  /// The look of this bar. What it leaves out comes from the
  /// [RefractionMasteryBarStyle] of the theme, and then from its tokens.
  final RefractionMasteryBarStyle? style;

  /// Creates a [RefractionMasteryBar].
  const RefractionMasteryBar({
    super.key,
    required this.value,
    this.label,
    this.leadingLabel,
    this.size = RefractionMasteryBarSize.md,
    this.muted = false,
    this.semanticLabel,
    this.style,
  });

  /// The height of a line above the bar, over its font size.
  static const double _headerLineHeight = 1.375;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = correctedStyle(context, style, (each) => each.of(size));
    final type = theme.resolvedTypography.caption;

    final fraction = value.isNaN ? 0.0 : value.clamp(0.0, 100.0) / 100;
    final radius =
        look?.borderRadius ?? BorderRadius.circular(theme.radiusPill);
    final height =
        look?.height ??
        switch (size) {
          RefractionMasteryBarSize.sm => 6.0,
          RefractionMasteryBarSize.md => 8.0,
          RefractionMasteryBarSize.lg => 12.0,
        };
    final fill = muted
        ? look?.mutedColor ?? colors.primary.withValues(alpha: 0.5)
        : look?.color ?? colors.primary;

    final header = Padding(
      padding: EdgeInsets.only(bottom: look?.spacing ?? 6),
      child: _Header(
        gap: theme.spacingMd,
        textDirection: Directionality.of(context),
        leading: switch (leadingLabel) {
          final leadingLabel? => Text(
            leadingLabel,
            style: type
                .copyWith(
                  height: _headerLineHeight,
                  color: colors.foreground,
                  fontWeight: FontWeight.w500,
                )
                .merge(look?.leadingLabelStyle),
          ),
          null => null,
        },
        trailing: switch (label) {
          final label? => Text(
            label,
            textAlign: TextAlign.end,
            style: type
                .copyWith(
                  height: _headerLineHeight,
                  color: colors.mutedForeground,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )
                .merge(look?.labelStyle),
          ),
          null => null,
        },
      ),
    );

    final track = ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        color:
            look?.trackColor ?? colors.mutedForeground.withValues(alpha: 0.2),
        alignment: AlignmentDirectional.centerStart,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: fraction),
          duration: motionOf(
            context,
            look?.duration ?? theme.motionDuration * 2,
          ),
          curve: Curves.easeOut,
          builder: (context, drawn, child) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: drawn,
            heightFactor: 1,
            child: child,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: fill, borderRadius: radius),
          ),
        ),
      ),
    );

    final percent = '${(fraction * 100).toStringAsFixed(0)}%';
    // The words above are read as they are; the bar is named and has a value.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leadingLabel != null || label != null) header,
        Semantics(
          container: true,
          role: SemanticsRole.progressBar,
          label: semanticLabel ?? leadingLabel ?? 'Mastery progress',
          value: percent,
          minValue: '0',
          maxValue: '100',
          child: track,
        ),
      ],
    );
  }
}

/// The labels above a bar, on one baseline: the one at the end takes its own
/// width up to [_Header.trailingShare] of the row, and the one at the start the
/// rest.
class _Header extends MultiChildRenderObjectWidget {
  static const double trailingShare = 0.6;

  final double gap;
  final TextDirection textDirection;
  final bool hasLeading;

  _Header({
    required this.gap,
    required this.textDirection,
    required Widget? leading,
    required Widget? trailing,
  }) : hasLeading = leading != null,
       super(children: [?leading, ?trailing]);

  @override
  _RenderHeader createRenderObject(BuildContext context) =>
      _RenderHeader(gap, textDirection, hasLeading);

  @override
  void updateRenderObject(BuildContext context, _RenderHeader renderObject) =>
      renderObject.update(gap, textDirection, hasLeading);
}

class _HeaderData extends ContainerBoxParentData<RenderBox> {}

class _RenderHeader extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _HeaderData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _HeaderData> {
  _RenderHeader(this._gap, this._textDirection, this._hasLeading);

  double _gap;
  TextDirection _textDirection;
  bool _hasLeading;

  void update(double gap, TextDirection textDirection, bool hasLeading) {
    if (gap == _gap &&
        textDirection == _textDirection &&
        hasLeading == _hasLeading) {
      return;
    }
    _gap = gap;
    _textDirection = textDirection;
    _hasLeading = hasLeading;
    markNeedsLayout();
  }

  RenderBox? get _leading => _hasLeading ? firstChild : null;
  RenderBox? get _trailing => _hasLeading && childCount < 2 ? null : lastChild;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _HeaderData) child.parentData = _HeaderData();
  }

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (width, child) => math.max(width, child.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    childCount > 1 ? _gap : 0,
    (width, child) => width + child.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  /// The widths of the two in a row [width] wide.
  (double, double) _widths(double width) {
    final trailing = math.min(
      _trailing?.getMaxIntrinsicWidth(double.infinity) ?? 0,
      width * _Header.trailingShare,
    );
    final gap = _trailing == null ? 0 : _gap;
    return (math.max(0, width - trailing - gap), trailing);
  }

  double _widthIn(BoxConstraints constraints) => constraints.hasBoundedWidth
      ? constraints.maxWidth
      : getMaxIntrinsicWidth(double.infinity);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = _widthIn(constraints);
    final (leading, trailing) = _widths(width);
    final height = math.max(
      _leading?.getDryLayout(BoxConstraints(maxWidth: leading)).height ?? 0,
      _trailing?.getDryLayout(BoxConstraints(maxWidth: trailing)).height ?? 0,
    );
    return constraints.constrain(Size(width, height));
  }

  @override
  void performLayout() {
    final width = _widthIn(constraints);
    final (leadingWidth, trailingWidth) = _widths(width);
    final rtl = _textDirection == TextDirection.rtl;
    final placed = <(RenderBox, double, double)>[];
    for (final (child, own, atStart) in [
      (_leading, leadingWidth, true),
      (_trailing, trailingWidth, false),
    ]) {
      if (child == null) continue;
      // No wider than its words, as a screen reader and a contrast check see it.
      child.layout(BoxConstraints(maxWidth: own), parentUsesSize: true);
      final baseline =
          child.getDistanceToBaseline(TextBaseline.alphabetic) ??
          child.size.height;
      placed.add((
        child,
        atStart != rtl ? 0 : width - child.size.width,
        baseline,
      ));
    }
    final line = placed.fold<double>(0, (most, it) => math.max(most, it.$3));
    var height = 0.0;
    for (final (child, x, baseline) in placed) {
      (child.parentData! as _HeaderData).offset = Offset(x, line - baseline);
      height = math.max(height, line - baseline + child.size.height);
    }
    size = constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
