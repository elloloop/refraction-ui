import 'package:flutter/material.dart';

import '../internal/focus_ring.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionCollapsible]. What a field leaves out comes from
/// the theme's tokens. Everything else is the look of what is put in it.
class RefractionCollapsibleStyle
    extends RefractionComponentStyle<RefractionCollapsibleStyle> {
  /// The fill behind the trigger under the pointer. Without one it has none.
  final Color? hoverBackground;

  /// The corners of that fill and of the focus ring.
  final BorderRadius? borderRadius;

  /// The ring around the trigger while it has the keyboard's focus.
  final Color? focusRingColor;

  /// The opacity of a trigger that is disabled.
  final double? disabledOpacity;

  /// How long the content takes to open or close.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionCollapsibleStyle({
    this.hoverBackground,
    this.borderRadius,
    this.focusRingColor,
    this.disabledOpacity,
    this.duration,
  });

  @override
  RefractionCollapsibleStyle merge(RefractionCollapsibleStyle? other) {
    if (other == null) return this;
    return RefractionCollapsibleStyle(
      hoverBackground: hoverBackground ?? other.hoverBackground,
      borderRadius: borderRadius ?? other.borderRadius,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      duration: duration ?? other.duration,
    );
  }
}

/// A compound widget that expands and collapses its content.
///
/// It holds whether its content is open, for its two parts:
/// [RefractionCollapsibleTrigger] and [RefractionCollapsibleContent]. They look
/// like what you put in them.
///
/// It can be used uncontrolled (with [defaultOpen]) or controlled
/// (passing [open] and [onOpenChange]).
///
/// ```dart
/// RefractionCollapsible(
///   child: Column(
///     crossAxisAlignment: CrossAxisAlignment.stretch,
///     children: [
///       RefractionCollapsibleTrigger(
///         child: Container(
///           padding: const EdgeInsets.all(12),
///           decoration: BoxDecoration(border: Border.all()),
///           child: const Text('Toggle Content'),
///         ),
///       ),
///       RefractionCollapsibleContent(
///         child: Container(
///           padding: const EdgeInsets.all(12),
///           child: const Text('This content is collapsible.'),
///         ),
///       ),
///     ],
///   ),
/// )
/// ```
class RefractionCollapsible extends StatefulWidget {
  /// Whether the collapsible is open. If provided, the collapsible operates
  /// in controlled mode.
  final bool? open;

  /// Whether the collapsible is open. Use [open].
  @Deprecated('Use open')
  bool? get isOpen => open;

  /// Whether the collapsible is open by default. Only used if [open] is null.
  final bool defaultOpen;

  /// Callback fired when the open state changes.
  final ValueChanged<bool>? onOpenChange;

  /// Whether the collapsible is disabled, preventing the trigger from working.
  final bool disabled;

  /// The widget below this widget in the tree, typically containing a trigger
  /// and content.
  final Widget child;

  /// The look of this one collapsible, before the theme's own collapsible
  /// style.
  final RefractionCollapsibleStyle? style;

  /// Creates a [RefractionCollapsible] state container.
  const RefractionCollapsible({
    super.key,
    bool? open,
    @Deprecated('Use open') bool? isOpen,
    this.defaultOpen = false,
    this.onOpenChange,
    this.disabled = false,
    this.style,
    required this.child,
  }) : open = open ?? isOpen;

  /// Retrieves the [RefractionCollapsibleState] from the given [context].
  static RefractionCollapsibleState of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_CollapsibleScope>();
    assert(
      scope != null,
      'RefractionCollapsible parts must be wrapped in a RefractionCollapsible.',
    );
    return scope!.state;
  }

  @override
  State<RefractionCollapsible> createState() => RefractionCollapsibleState();
}

/// The state of a [RefractionCollapsible], for its parts.
class RefractionCollapsibleState extends State<RefractionCollapsible>
    with SingleTickerProviderStateMixin {
  late bool _isOpen;

  /// Runs from 0, closed, to 1, open.
  late AnimationController animationController;

  /// Names the content to a screen reader, for the trigger that opens it.
  late final String _contentId =
      'refraction-collapsible-${identityHashCode(this)}';

  /// Whether the collapsible is currently open.
  bool get isOpen => widget.open ?? _isOpen;

  @override
  void initState() {
    super.initState();
    _isOpen = widget.open ?? widget.defaultOpen;
    animationController = AnimationController(
      vsync: this,
      value: _isOpen ? 1.0 : 0.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _setDuration();
  }

  void _setDuration() {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    animationController.duration = motionOf(context, style?.duration);
  }

  @override
  void didUpdateWidget(RefractionCollapsible oldWidget) {
    super.didUpdateWidget(oldWidget);
    _setDuration();
    if (widget.open != null && widget.open != oldWidget.open) {
      if (widget.open!) {
        animationController.forward();
      } else {
        animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  /// Toggles the open state of the collapsible.
  void toggle() {
    if (!widget.disabled) _toggle();
  }

  void _toggle() {
    final newValue = !isOpen;

    if (widget.open == null) {
      setState(() {
        _isOpen = newValue;
      });
      if (_isOpen) {
        animationController.forward();
      } else {
        animationController.reverse();
      }
    }

    widget.onOpenChange?.call(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return _CollapsibleScope(
      state: this,
      isOpen: isOpen,
      disabled: widget.disabled,
      style: widget.style,
      child: widget.child,
    );
  }
}

class _CollapsibleScope extends InheritedWidget {
  final RefractionCollapsibleState state;
  final bool isOpen;
  final bool disabled;
  final RefractionCollapsibleStyle? style;

  const _CollapsibleScope({
    required this.state,
    required this.isOpen,
    required this.disabled,
    required this.style,
    required super.child,
  });

  @override
  bool updateShouldNotify(_CollapsibleScope oldWidget) {
    return isOpen != oldWidget.isOpen ||
        disabled != oldWidget.disabled ||
        style != oldWidget.style;
  }
}

/// The button that toggles the collapsible open or closed.
class RefractionCollapsibleTrigger extends StatelessWidget {
  /// The widget to display as the trigger button.
  final Widget child;

  /// Called when it is pressed, before the content opens or closes.
  final VoidCallback? onTap;

  /// Whether this trigger is disabled. Without it the trigger follows
  /// [RefractionCollapsible.disabled].
  final bool? disabled;

  /// Creates a [RefractionCollapsibleTrigger].
  const RefractionCollapsibleTrigger({
    super.key,
    required this.child,
    this.onTap,
    this.disabled,
  });

  @override
  Widget build(BuildContext context) {
    final state = RefractionCollapsible.of(context);
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, state.widget.style);
    final disabled = this.disabled ?? state.widget.disabled;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusSm);

    return Opacity(
      opacity: disabled ? style?.disabledOpacity ?? theme.disabledOpacity : 1,
      child: Pressable(
        onPressed: disabled
            ? null
            : () {
                onTap?.call();
                state._toggle();
              },
        builder: (context, hovered, focused) => Semantics(
          expanded: state.isOpen,
          // Closed content is out of the tree a screen reader reads, so there
          // is nothing to name then.
          controlsNodes: state.isOpen ? {state._contentId} : null,
          child: Container(
            decoration: BoxDecoration(
              color: hovered ? style?.hoverBackground : null,
              borderRadius: radius,
            ),
            foregroundDecoration: focusRing(
              shown: focused,
              color: style?.focusRingColor ?? theme.colors.ring,
              width: theme.focusRingWidth,
              borderRadius: radius,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The content that is revealed or hidden by the [RefractionCollapsible].
class RefractionCollapsibleContent extends StatelessWidget {
  /// The content widget.
  final Widget child;

  /// The curve used for the size animation.
  final Curve curve;

  /// Creates a [RefractionCollapsibleContent].
  const RefractionCollapsibleContent({
    super.key,
    required this.child,
    this.curve = _easeOut,
  });

  /// Quick at first and slow at the end.
  static const _easeOut = Cubic(0, 0, 0.2, 1);

  @override
  Widget build(BuildContext context) {
    final state = RefractionCollapsible.of(context);
    final open = state.animationController.drive(CurveTween(curve: curve));

    // What is closed has no height but is still there: neither the keyboard nor
    // a screen reader may find it.
    return ExcludeFocus(
      excluding: !state.isOpen,
      child: ExcludeSemantics(
        excluding: !state.isOpen,
        child: Semantics(
          identifier: state._contentId,
          container: true,
          explicitChildNodes: true,
          child: SizeTransition(
            sizeFactor: open,
            // The content stays where it is and is uncovered from the top.
            alignment: AlignmentDirectional.topStart,
            child: FadeTransition(opacity: open, child: child),
          ),
        ),
      ),
    );
  }
}
