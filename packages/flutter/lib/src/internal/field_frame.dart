import 'package:flutter/material.dart';

import '../components/field.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'field_group.dart';
import 'focus_ring.dart';
import 'theme_measures.dart';

/// The shadow under a field that is typed into: a soft one, and none while its
/// text can only be read.
List<BoxShadow>? fieldShadow(
  RefractionThemeData data, {
  bool readOnly = false,
}) => readOnly ? null : data.elevationSm;

/// The frame of a control that is typed into: its fill, outline, corners, room
/// and focus ring. What is left out comes from the theme.
///
/// For the package's own widgets. The ring lies over the outline, so nothing
/// moves when the control gets the focus. A press anywhere in the frame is a
/// press on the control.
///
/// In a [FieldGroup] it draws no outline, corners, shadow or ring: the group
/// does, around all of its parts, and it fills a row whose text can only be read.
/// The control is as high as it would be alone.
class FieldFrame extends StatefulWidget {
  /// Whether the control has the focus.
  final bool focused;

  /// Whether the control is dimmed and takes no input. It keeps its fill, so it
  /// is told from one that is [readOnly].
  final bool disabled;

  /// How visible a [disabled] control is. The theme says it by default.
  final double? disabledOpacity;

  /// Whether the text can be read and copied but not changed. The frame is
  /// filled, and does not answer the pointer.
  final bool readOnly;

  /// What a press beside the control does: give it the focus.
  final VoidCallback onTap;

  /// The outline and ring of a state such as "invalid", over the usual ones.
  final Color? stateColor;

  /// Whether [stateColor] says that the value is right, and not that it is
  /// wrong. A group may have a color of its own for each.
  final bool valid;

  final Color? background;
  final Color? borderColor;
  final Color? hoverBorderColor;
  final Color? focusRingColor;
  final double? borderWidth;
  final BorderRadius? borderRadius;
  final double? minHeight;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? shadow;
  final Widget child;

  const FieldFrame({
    super.key,
    required this.focused,
    required this.disabled,
    required this.onTap,
    required this.child,
    this.disabledOpacity,
    this.readOnly = false,
    this.stateColor,
    this.valid = false,
    this.background,
    this.borderColor,
    this.hoverBorderColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.minHeight,
    this.padding,
    this.shadow,
  });

  @override
  State<FieldFrame> createState() => _FieldFrameState();
}

class _FieldFrameState extends State<FieldFrame> {
  bool _hovered = false;

  /// Whether the pointer is on a [BesideFieldText].
  bool _beside = false;

  void _setBeside(bool beside) {
    if (mounted) setState(() => _beside = beside);
  }

  FieldGroupScope? _scope;

  FieldGroup? get _group => _scope?.group;

  void _report() => _group?.report(
    this,
    focused: widget.focused && !widget.disabled,
    readOnly: widget.readOnly,
    stateColor: widget.stateColor,
    valid: widget.valid,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = FieldGroupScope.maybeOf(context);
    if (scope?.group != _group) _group?.remove(this);
    _scope = scope;
    _report();
  }

  @override
  void didUpdateWidget(FieldFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    _report();
  }

  @override
  void dispose() {
    _group?.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final enabled = !widget.disabled;
    final grouped = _group != null;
    final radius = grouped
        ? BorderRadius.zero
        : widget.borderRadius ?? BorderRadius.circular(data.radiusSm);
    final hovered =
        (_hovered && !_beside) ||
        RefractionFieldControl.labelHoveredOf(context);
    // Without a color it still takes its room, so the text does not move.
    final outline = grouped
        ? const Color(0x00000000)
        : widget.stateColor ??
              (hovered && enabled && !widget.readOnly
                  ? widget.hoverBorderColor ??
                        widget.borderColor ??
                        colors.foreground.withValues(alpha: 0.25)
                  : widget.borderColor ?? colors.input);

    return Opacity(
      opacity: enabled ? 1 : widget.disabledOpacity ?? data.disabledOpacity,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: enabled
            ? SystemMouseCursors.text
            : SystemMouseCursors.forbidden,
        // A press on the frame is not one outside the text, which would take
        // the focus away.
        child: TextFieldTapRegion(
          child: GestureDetector(
            onTap: enabled ? widget.onTap : null,
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : data.motionDuration,
              curve: data.motionCurve,
              constraints: BoxConstraints(minHeight: widget.minHeight ?? 0),
              padding: grouped
                  ? _scope!.roomIn(widget.padding, Directionality.of(context))
                  : widget.padding,
              decoration: BoxDecoration(
                color: grouped && _scope!.fillsRow && widget.readOnly
                    ? null
                    : widget.background ??
                          (widget.readOnly
                              ? colors.muted
                              : (grouped ? null : colors.background)),
                borderRadius: radius,
                boxShadow: grouped ? null : widget.shadow,
                border: Border.all(
                  color: outline,
                  width: widget.borderWidth ?? data.lineWidth,
                ),
              ),
              // Always there, if only empty: a decoration that comes and goes
              // builds the text field anew, which then loses the keyboard.
              foregroundDecoration:
                  focusRing(
                    shown: widget.focused && enabled && !grouped,
                    color:
                        widget.stateColor ??
                        widget.focusRingColor ??
                        colors.ring,
                    width: data.focusRingWidth,
                    borderRadius: radius,
                    gap: fieldRingGap,
                  ) ??
                  BoxDecoration(borderRadius: radius),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A button or the like inside a [FieldFrame]: the pointer on it is not on the
/// field, whose outline stays as it is.
class BesideFieldText extends StatelessWidget {
  final Widget child;

  const BesideFieldText({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final frame = context.findAncestorStateOfType<_FieldFrameState>();
    return MouseRegion(
      onEnter: (_) => frame?._setBeside(true),
      onExit: (_) => frame?._setBeside(false),
      child: child,
    );
  }
}
