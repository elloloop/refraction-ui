import 'package:flutter/material.dart';
import '../theme/refraction_theme.dart';
import 'field_group.dart';

/// The frame of a control that is typed into: its fill, outline, corners, room
/// and focus ring. What is left out comes from the theme.
///
/// For the package's own widgets. The ring lies over the outline, so nothing
/// moves when the control gets the focus. A press anywhere in the frame is a
/// press on the control.
///
/// In a [FieldGroup] it draws no outline, corners, shadow or ring: the group
/// does, around all of its parts. It is as high as it would be alone.
class FieldFrame extends StatefulWidget {
  /// Whether the control has the focus.
  final bool focused;

  /// Whether the control is dimmed and takes no input.
  final bool disabled;

  /// Whether the text can be read and copied but not changed. The frame is
  /// filled, and does not answer the pointer.
  final bool readOnly;

  /// What a press beside the control does: give it the focus.
  final VoidCallback onTap;

  /// The outline and ring of a state such as "invalid", over the usual ones.
  final Color? stateColor;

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
    this.readOnly = false,
    this.stateColor,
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
  FieldGroup? _group;

  void _report() => _group?.report(
    this,
    focused: widget.focused && !widget.disabled,
    stateColor: widget.stateColor,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final group = FieldGroupScope.maybeOf(context);
    if (group != _group) _group?.remove(this);
    _group = group;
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
    // Without a color it still takes its room, so the text does not move.
    final outline = grouped
        ? const Color(0x00000000)
        : widget.stateColor ??
              (_hovered && enabled && !widget.readOnly
                  ? widget.hoverBorderColor ??
                        widget.borderColor ??
                        colors.foreground.withValues(alpha: 0.25)
                  : widget.borderColor ?? colors.input);

    return Opacity(
      opacity: enabled ? 1 : data.disabledOpacity,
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
              padding: widget.padding,
              decoration: BoxDecoration(
                color:
                    widget.background ??
                    (widget.disabled || widget.readOnly
                        ? colors.muted
                        : (grouped ? null : colors.background)),
                borderRadius: radius,
                boxShadow: grouped ? null : widget.shadow,
                border: Border.all(
                  color: outline,
                  width: widget.borderWidth ?? data.borderWidth,
                ),
              ),
              // Always there, if only empty: a decoration that comes and goes
              // builds the text field anew, which then loses the keyboard.
              foregroundDecoration: BoxDecoration(
                borderRadius: radius,
                border: widget.focused && enabled && !grouped
                    ? Border.all(
                        color:
                            widget.stateColor ??
                            widget.focusRingColor ??
                            colors.ring,
                        width: data.focusRingWidth,
                      )
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
