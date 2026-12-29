import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../components/button.dart';
import '../theme/refraction_theme.dart';
import 'label_tooltip.dart';
import 'line_icons.dart';

/// A button of an editor's toolbar: an icon alone, named by a tooltip.
class EditorToolButton extends StatelessWidget {
  final RefractionIconShape icon;
  final String label;

  /// The icon. Defaults to the ghost button's own color.
  final Color? color;

  /// The look of the button, which [color] is left out for.
  final RefractionButtonStyle? style;

  /// Whether the button is 32 by 32 with an icon of 16, and not 40 by 40 with
  /// one of 18.
  final bool small;

  /// Whether its format is on, for a button that turns one on and off.
  final bool? toggled;

  /// The keys that do the same, such as `⌘B`, which the tooltip adds to the
  /// name.
  final String? keys;

  final VoidCallback onPressed;

  const EditorToolButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.style,
    this.small = false,
    this.toggled,
    this.keys,
  });

  @override
  Widget build(BuildContext context) => LabelTooltip(
    label: keys == null ? label : '$label ($keys)',
    child: MergeSemantics(
      child: Semantics(
        toggled: toggled,
        child: RefractionButton(
          variant: RefractionButtonVariant.ghost,
          size: small ? RefractionButtonSize.iconSm : RefractionButtonSize.icon,
          semanticLabel: label,
          onPressed: onPressed,
          style:
              style ??
              (color == null ? null : RefractionButtonStyle(foreground: color)),
          child: RefractionIcon(icon, size: small ? 16 : 18),
        ),
      ),
    ),
  );
}

/// The text of an editor, without a frame of its own, in the theme's caret and
/// selection colors.
class EditorTextTheme extends StatelessWidget {
  final Widget child;

  const EditorTextTheme({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final primary = RefractionTheme.of(context).data.colors.primary;
    return TextSelectionTheme(
      data: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.2),
        selectionHandleColor: primary,
      ),
      child: child,
    );
  }
}

/// Two panes of the same width side by side, both as high as the higher one,
/// or one above the other where one would get less than [paneMinWidth].
///
/// What lies behind them shows through [gap] as the line between them. A
/// layout builder has no size of its own, which a dialog around it asks for.
class EditorPanes extends MultiChildRenderObjectWidget {
  final double paneMinWidth;
  final double gap;

  EditorPanes({
    super.key,
    required this.paneMinWidth,
    required this.gap,
    required Widget first,
    required Widget second,
  }) : super(children: [first, second]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEditorPanes(paneMinWidth, gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEditorPanes).update(
        paneMinWidth,
        gap,
        Directionality.of(context),
      );
}

class _PaneParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEditorPanes extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PaneParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PaneParentData> {
  _RenderEditorPanes(this._paneMinWidth, this._gap, this._textDirection);

  double _paneMinWidth;
  double _gap;
  TextDirection _textDirection;

  void update(double paneMinWidth, double gap, TextDirection textDirection) {
    if (paneMinWidth == _paneMinWidth &&
        gap == _gap &&
        textDirection == _textDirection) {
      return;
    }
    _paneMinWidth = paneMinWidth;
    _gap = gap;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PaneParentData) {
      child.parentData = _PaneParentData();
    }
  }

  /// The width of each pane beside the other, or null where they are stacked.
  double? _half(double width) {
    final half = (width - _gap) / 2;
    return half < _paneMinWidth ? null : half;
  }

  double _heightOf(RenderBox pane, double width) =>
      pane.getMaxIntrinsicHeight(width);

  Size _place(BoxConstraints constraints, {required bool dry}) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final first = firstChild!;
    final second = lastChild!;
    final half = _half(width);
    final pane = half ?? width;
    var (top, bottom) = (_heightOf(first, pane), _heightOf(second, pane));
    if (half != null) top = bottom = math.max(top, bottom);
    if (!dry) {
      first.layout(BoxConstraints.tight(Size(pane, top)));
      second.layout(BoxConstraints.tight(Size(pane, bottom)));
      final rtl = _textDirection == TextDirection.rtl;
      final after = pane + _gap;
      (first.parentData! as _PaneParentData).offset = half != null && rtl
          ? Offset(after, 0)
          : Offset.zero;
      (second.parentData! as _PaneParentData).offset = half == null
          ? Offset(0, top + _gap)
          : Offset(rtl ? 0 : after, 0);
    }
    return constraints.constrain(
      Size(width, half == null ? top + _gap + bottom : top),
    );
  }

  @override
  void performLayout() => size = _place(constraints, dry: false);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, dry: true);

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    firstChild!.getMinIntrinsicWidth(double.infinity),
    lastChild!.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      2 *
          [
            _paneMinWidth,
            firstChild!.getMaxIntrinsicWidth(double.infinity),
            lastChild!.getMaxIntrinsicWidth(double.infinity),
          ].reduce(math.max) +
      _gap;

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _place(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
