import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/refraction_colors.dart';
import '../theme/refraction_theme.dart';

/// The box every tooltip of the package is drawn in.
BoxDecoration tooltipDecoration(RefractionColors colors) => BoxDecoration(
  color: colors.popover,
  borderRadius: BorderRadius.circular(6),
  border: Border.all(color: colors.border),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ],
);

/// The space around a tooltip's text.
const EdgeInsets tooltipPadding = EdgeInsets.symmetric(
  horizontal: 12,
  vertical: 8,
);

/// Shows the name of a control that has no visible text: under a mouse, on a
/// long press, and while the keyboard's focus is on it. Escape hides it.
///
/// For the package's own widgets. A screen reader does not hear it, because the
/// control already has the same name.
class LabelTooltip extends StatefulWidget {
  final String label;

  /// Turns the tooltip off without rebuilding [child], which would lose its
  /// focus.
  final bool enabled;

  /// Opens the tooltip after the end of [child] instead of above it.
  final bool beside;

  final Widget child;

  const LabelTooltip({
    super.key,
    required this.label,
    required this.child,
    this.enabled = true,
    this.beside = false,
  });

  @override
  State<LabelTooltip> createState() => _LabelTooltipState();
}

class _LabelTooltipState extends State<LabelTooltip> {
  static const double _gap = 8;

  final _tooltip = GlobalKey<TooltipState>();

  /// [Tooltip] leaves the tree around its child when it is turned off; the key
  /// keeps the child, and its focus, through that.
  final _child = GlobalKey();

  bool _focused = false;

  void _onFocusChange(bool focused) {
    _focused = focused;
    if (!focused) {
      Tooltip.dismissAllToolTips();
    } else if (FocusManager.instance.highlightMode ==
        FocusHighlightMode.traditional) {
      // The control that loses the focus may hear of it after this one, and
      // hides every tooltip.
      scheduleMicrotask(() {
        if (_focused && widget.enabled) {
          _tooltip.currentState?.ensureTooltipVisible();
        }
      });
    }
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        Tooltip.dismissAllToolTips()) {
      // The next Escape reaches a dialog around the control. Flutter does the
      // same by itself from 3.50 on.
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Centred on the control's height, after its end, inside the window.
  Offset _beside(TooltipPositionContext position, TextDirection direction) {
    final half = position.targetSize.width / 2 + _gap;
    final x = direction == TextDirection.ltr
        ? position.target.dx + half
        : position.target.dx - half - position.tooltipSize.width;
    final y = position.target.dy - position.tooltipSize.height / 2;
    final room = position.overlaySize - position.tooltipSize as Offset;
    return Offset(
      x.clamp(0, room.dx < 0 ? 0 : room.dx),
      y.clamp(0, room.dy < 0 ? 0 : room.dy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final direction = Directionality.of(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _onFocusChange,
      onKeyEvent: _onKeyEvent,
      child: TooltipVisibility(
        visible: widget.enabled,
        child: Tooltip(
          key: _tooltip,
          message: widget.label,
          excludeFromSemantics: true,
          waitDuration: const Duration(milliseconds: 300),
          textStyle: theme.textStyle.copyWith(
            color: theme.colors.popoverForeground,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          decoration: tooltipDecoration(theme.colors),
          padding: tooltipPadding,
          preferBelow: false,
          verticalOffset: 24,
          positionDelegate: widget.beside
              ? (position) => _beside(position, direction)
              : null,
          child: KeyedSubtree(key: _child, child: widget.child),
        ),
      ),
    );
  }
}
